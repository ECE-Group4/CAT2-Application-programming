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
