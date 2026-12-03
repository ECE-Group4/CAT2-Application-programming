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
