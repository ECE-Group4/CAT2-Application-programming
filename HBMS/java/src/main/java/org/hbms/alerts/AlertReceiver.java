package org.hbms.alerts;

import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.List;
import java.util.concurrent.*;

public final class AlertReceiver implements AutoCloseable {
    private static final int MAX_FRAME = 8192;
    private final String host;
    private final int port;
    private final Path inbox;
    private static final Object INBOX_LOCK = new Object();
    private final ExecutorService clients = Executors.newCachedThreadPool();
    private final List<Subscriber> subscribers = new CopyOnWriteArrayList<>();
    private final CountDownLatch boundLatch = new CountDownLatch(1);
    private volatile boolean running;
    private volatile int boundPort = -1;
    private ServerSocket server;

    public AlertReceiver(String host, int port, Path inbox) {
        this.host = host;
        this.port = port;
        this.inbox = inbox;
    }

    public int awaitBoundPort(long timeout, TimeUnit unit) throws InterruptedException {
        if (!boundLatch.await(timeout, unit)) {
            throw new IllegalStateException("Timed out waiting for AlertReceiver socket bind");
        }
        return boundPort;
    }

    public int getBoundPort() {
        return boundPort;
    }

    public void start() throws IOException {
        Path parent = inbox.toAbsolutePath().getParent();
        if (parent != null) Files.createDirectories(parent);
        server = new ServerSocket();
        server.setReuseAddress(true);
        server.bind(new InetSocketAddress(host, port));
        boundPort = server.getLocalPort();
        running = true;
        boundLatch.countDown();
        System.out.printf("HBMS biomedical workshop alert server listening on %s:%d; inbox=%s%n",
                host, boundPort, inbox.toAbsolutePath());
        while (running) {
            try {
                Socket socket = server.accept();
                socket.setSoTimeout(10000);
                clients.submit(() -> handle(socket));
            } catch (SocketException ex) {
                if (running) throw ex;
            }
        }
    }

    private void handle(Socket socket) {
        try {
            BufferedInputStream input = new BufferedInputStream(socket.getInputStream());
            BufferedWriter output = new BufferedWriter(new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8));
            byte[] frame = readFrame(input);
            if (frame == null) {
                socket.close();
                return;
            }
            String frameStr = new String(frame, StandardCharsets.UTF_8).trim();
            if ("SUBSCRIBE".equalsIgnoreCase(frameStr)) {
                handleSubscriber(socket, output);
                return;
            }
            try (socket; input; output) {
                try {
                    AlertMessage message = AlertMessage.fromJson(frameStr);
                    message.validate();

                    // Append one complete line and force it to stable storage before acknowledging receipt.
                    String canonicalJson = message.toJson();
                    byte[] line = (canonicalJson + System.lineSeparator()).getBytes(StandardCharsets.UTF_8);
                    synchronized (INBOX_LOCK) {
                        try (FileChannelAppend append = new FileChannelAppend(inbox)) {
                            append.write(line);
                        }
                    }

                    // Broadcast urgent alert to workshop console and all connected workshop monitor clients.
                    System.out.printf("[WORKSHOP BROADCAST] %s | Asset: %s | Ward: %s | %s%n",
                            message.severity(), message.assetCode(), message.ward(), message.description());
                    broadcast(canonicalJson);

                    String ack = "{\"messageId\":\"" + AlertMessage.escapeJson(message.messageId()) + "\",\"status\":\"RECEIVED\"}";
                    output.write(ack);
                    output.newLine();
                    output.flush();
                } catch (Exception ex) {
                    String rejected = "{\"status\":\"REJECTED\",\"reason\":\"" + AlertMessage.escapeJson(safe(ex.getMessage())) + "\"}";
                    output.write(rejected);
                    output.newLine();
                    output.flush();
                }
            }
        } catch (IOException ex) {
            if (running) System.err.println("Client connection ended: " + ex.getMessage());
        }
    }

    private void handleSubscriber(Socket socket, BufferedWriter output) {
        Subscriber sub = new Subscriber(socket, output);
        try {
            socket.setSoTimeout(0);
            synchronized (sub) {
                output.write("{\"status\":\"SUBSCRIBED\"}");
                output.newLine();
                output.flush();
            }
            subscribers.add(sub);
            // Keep subscriber registered until remote peer disconnects or server shuts down.
            while (running && socket.getInputStream().read() != -1) {
                // ignore keepalive bytes
            }
        } catch (IOException ignored) {
        } finally {
            subscribers.remove(sub);
            sub.closeQuietly();
        }
    }

    private void broadcast(String jsonLine) {
        for (Subscriber sub : subscribers) {
            if (!sub.sendLine(jsonLine)) {
                subscribers.remove(sub);
                sub.closeQuietly();
            }
        }
    }

    private static byte[] readFrame(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        int b;
        while ((b = in.read()) != -1) {
            if (b == '\n') break;
            if (out.size() >= MAX_FRAME) throw new IOException("frame exceeds 8192 bytes");
            if (b != '\r') out.write(b);
        }
        if (out.size() == 0 && b == -1) return null;
        return out.toByteArray();
    }

    private static String safe(String s) {
        return s == null ? "invalid request" : s.replace('\n', ' ').replace('\r', ' ');
    }

    @Override
    public void close() throws IOException {
        running = false;
        for (Subscriber sub : subscribers) {
            sub.closeQuietly();
        }
        subscribers.clear();
        if (server != null) server.close();
        clients.shutdownNow();
    }

    private static final class Subscriber {
        private final Socket socket;
        private final BufferedWriter writer;

        Subscriber(Socket socket, BufferedWriter writer) {
            this.socket = socket;
            this.writer = writer;
        }

        synchronized boolean sendLine(String line) {
            try {
                writer.write(line);
                writer.newLine();
                writer.flush();
                return true;
            } catch (IOException ex) {
                return false;
            }
        }

        void closeQuietly() {
            try { socket.close(); } catch (IOException ignored) {}
        }
    }

    private static final class FileChannelAppend implements AutoCloseable {
        private final java.nio.channels.FileChannel channel;
        FileChannelAppend(Path path) throws IOException {
            channel = java.nio.channels.FileChannel.open(path, StandardOpenOption.CREATE, StandardOpenOption.WRITE, StandardOpenOption.APPEND);
        }
        void write(byte[] data) throws IOException {
            java.nio.ByteBuffer buffer = java.nio.ByteBuffer.wrap(data);
            while (buffer.hasRemaining()) channel.write(buffer);
            channel.force(true);
        }
        public void close() throws IOException { channel.close(); }
    }
}
