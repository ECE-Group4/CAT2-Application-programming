package org.hbms.alerts;

import java.time.OffsetDateTime;
import java.util.HashMap;
import java.util.Map;
import java.util.UUID;

public record AlertMessage(String messageId, String assetCode, String ward, String severity,
                           String reportedAt, String description) {
    public void validate() {
        try { UUID.fromString(messageId); } catch (Exception ex) { throw new IllegalArgumentException("messageId must be a UUID"); }
        require(assetCode, 40, "assetCode");
        require(ward, 80, "ward");
        require(description, 1000, "description");
        if (!severity.matches("CRITICAL|HIGH|MEDIUM|LOW")) throw new IllegalArgumentException("invalid severity");
