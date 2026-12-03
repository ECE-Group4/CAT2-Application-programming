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
