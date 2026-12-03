package org.hbms.alerts;

import java.io.*;
import java.net.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.concurrent.TimeUnit;

public final class AlertMessageSmokeTest {
    private static int checks;

    public static void main(String[] args) throws Exception {
        // 1. Schema & Validation Checks
        AlertMessage valid = new AlertMessage("123e4567-e89b-12d3-a456-426614174000", "ASSET-VENT-001", "ICU",
                "CRITICAL", "2026-12-11T10:00:00+03:00", "Ventilator failed power-on self-test");
        valid.validate();
        check(true, "valid alert accepted");

        AlertMessage roundTrip = AlertMessage.fromJson(valid.toJson());
        check(valid.equals(roundTrip), "JSON serialization round-trip preserves all fields");

        expectInvalid(new AlertMessage("bad", "ASSET-VENT-001", "ICU", "CRITICAL", valid.reportedAt(), "Failure"), "invalid UUID rejected");
        expectInvalid(new AlertMessage(valid.messageId(), "ASSET-VENT-001", "ICU", "URGENT", valid.reportedAt(), "Failure"), "unknown severity rejected");
        expectInvalid(new AlertMessage(valid.messageId(), " ", "ICU", "CRITICAL", valid.reportedAt(), "Failure"), "blank asset rejected");
        expectInvalid(new AlertMessage(valid.messageId(), "ASSET-VENT-001", "ICU", "CRITICAL", "yesterday", "Failure"), "invalid timestamp rejected");
        expectInvalid(new AlertMessage(valid.messageId(), "ASSET-VENT-001", "ICU", "CRITICAL", valid.reportedAt(), "x".repeat(1001)), "oversized description rejected");

        // 2. Live TCP Client-Server + Durable Inbox + Real-Time Workshop Broadcast Checks
        Path tmpDir = Files.createTempDirectory("hbms-java-socket-test");
        Path inbox = tmpDir.resolve("alerts.jsonl");
        try (AlertReceiver receiver = new AlertReceiver("127.0.0.1", 0, inbox)) {
            Thread serverThread = new Thread(() -> {
                try {
                    receiver.start();
                } catch (IOException ignored) {
                }
            }, "hbms-test-server");
            serverThread.setDaemon(true);
            serverThread.start();

            int port = receiver.awaitBoundPort(5, TimeUnit.SECONDS);
            check(port > 0, "TCP alert receiver bound to ephemeral port");

            // Connect a workshop monitor subscriber to verify real-time alert broadcasting
            try (Socket subSocket = new Socket("127.0.0.1", port)) {
                subSocket.setSoTimeout(5000);
                BufferedWriter subOut = new BufferedWriter(new OutputStreamWriter(subSocket.getOutputStream(), StandardCharsets.UTF_8));
                BufferedReader subIn = new BufferedReader(new InputStreamReader(subSocket.getInputStream(), StandardCharsets.UTF_8));
                subOut.write("SUBSCRIBE");
                subOut.newLine();
                subOut.flush();
                String subAck = subIn.readLine();
                check(subAck != null && subAck.contains("SUBSCRIBED"), "workshop monitor subscribed to broadcasts");

                // Send an urgent alert from a simulated Ward PC via AlertSender
                AlertSender.send("127.0.0.1", port, "ASSET-VENT-001", "ICU", "CRITICAL", "Ventilator inspiratory pressure drop");
                check(true, "ward TCP alert sent and acknowledged as RECEIVED");

                // Verify real-time broadcast arrived at workshop monitor
                String broadcastLine = subIn.readLine();
                check(broadcastLine != null && broadcastLine.contains("ASSET-VENT-001") && broadcastLine.contains("CRITICAL"),
                        "workshop monitor received real-time TCP broadcast");

                // Verify durable JSONL inbox persistence
                String persisted = Files.readString(inbox, StandardCharsets.UTF_8);
                check(persisted.contains("ASSET-VENT-001") && persisted.contains("Ventilator inspiratory pressure drop"),
                        "alert durably persisted to alerts.jsonl inbox");
            }

            // Verify malformed packet returns REJECTED over TCP
            try (Socket badSocket = new Socket("127.0.0.1", port)) {
                badSocket.setSoTimeout(5000);
                BufferedWriter out = new BufferedWriter(new OutputStreamWriter(badSocket.getOutputStream(), StandardCharsets.UTF_8));
                BufferedReader in = new BufferedReader(new InputStreamReader(badSocket.getInputStream(), StandardCharsets.UTF_8));
                out.write("{\"messageId\":\"not-a-uuid\",\"assetCode\":\"ASSET-VENT-001\",\"ward\":\"ICU\",\"severity\":\"INVALID\",\"reportedAt\":\"bad\",\"description\":\"test\"}");
                out.newLine();
                out.flush();
                String resp = in.readLine();
                check(resp != null && resp.contains("REJECTED"), "invalid TCP packet rejected cleanly");
            }
        } finally {
            Files.deleteIfExists(inbox);
            Files.deleteIfExists(tmpDir);
        }

        System.out.println("Java alert validation & live TCP socket broadcast checks passed: " + checks);
    }

    private static void expectInvalid(AlertMessage m, String label) {
        try {
            m.validate();
            throw new AssertionError(label);
        } catch (IllegalArgumentException expected) {
            check(true, label);
        }
    }

    private static void check(boolean ok, String label) {
        if (!ok) throw new AssertionError(label);
        checks++;
    }
}
