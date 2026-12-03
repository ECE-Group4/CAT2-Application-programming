package org.hbms.alerts;

import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Path;
import java.util.*;

public final class AlertApplication {
    public static void main(String[] args) throws Exception {
        Map<String,String> options = parse(args);
        if (options.containsKey("server")) {
            String host = options.getOrDefault("host", "0.0.0.0");
            int port = Integer.parseInt(options.getOrDefault("port", "5055"));
            Path inbox = Path.of(options.getOrDefault("inbox", "../integration/inbox/alerts.jsonl"));
            new AlertReceiver(host, port, inbox).start();
        } else if (options.containsKey("send")) {
            AlertSender.send(required(options,"host"), Integer.parseInt(options.getOrDefault("port","5055")),
                    required(options,"asset"), required(options,"ward"), required(options,"severity"), required(options,"description"));
        } else if (options.containsKey("listen")) {
            String host = options.getOrDefault("host", "127.0.0.1");
            int port = Integer.parseInt(options.getOrDefault("port", "5055"));
            listenForBroadcasts(host, port);
        } else {
            System.out.println("HBMS Alert Service\n"
                    + "Server  : --server [--host 0.0.0.0] [--port 5055] [--inbox path]\n"
                    + "Sender  : --send --host <workshop> [--port 5055] --asset <code> --ward <ward> --severity <level> --description <text>\n"
                    + "Listener: --listen [--host 127.0.0.1] [--port 5055]");
        }
    }

    private static void listenForBroadcasts(String host, int port) throws IOException {
        try (Socket socket = new Socket()) {
            socket.connect(new InetSocketAddress(host, port), 5000);
            try (BufferedWriter out = new BufferedWriter(new OutputStreamWriter(socket.getOutputStream(), StandardCharsets.UTF_8));
                 BufferedReader in = new BufferedReader(new InputStreamReader(socket.getInputStream(), StandardCharsets.UTF_8))) {
                out.write("SUBSCRIBE");
                out.newLine();
                out.flush();
                String line;
                while ((line = in.readLine()) != null) {
                    System.out.println(line);
                }
            }
        }
    }

    private static String required(Map<String,String> o, String key) {
        String v = o.get(key);
        if (v == null || v.isBlank()) throw new IllegalArgumentException("Missing --" + key);
        return v;
    }

    private static Map<String,String> parse(String[] args) {
        Map<String,String> map = new HashMap<>();
        for (int i = 0; i < args.length; i++) {
            String a = args[i];
            if (!a.startsWith("--")) continue;
            String k = a.substring(2);
            if (k.equals("server") || k.equals("send") || k.equals("listen")) {
                map.put(k, "true");
            } else {
                if (i + 1 >= args.length) throw new IllegalArgumentException("Missing value for " + a);
                map.put(k, args[++i]);
            }
        }
        return map;
    }
}
