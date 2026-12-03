package org.hbms.alerts;

import static org.junit.jupiter.api.Assertions.*;
import java.io.*;
import java.net.Socket;
import java.nio.charset.StandardCharsets;
import java.nio.file.*;
import java.util.concurrent.TimeUnit;
import org.junit.jupiter.api.Test;

class AlertMessageTest {
    private AlertMessage valid() {
        return new AlertMessage("123e4567-e89b-12d3-a456-426614174000", "ASSET-VENT-001", "ICU",
                "CRITICAL", "2026-12-11T10:00:00+03:00", "Ventilator failed power-on self-test");
    }
