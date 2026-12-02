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
