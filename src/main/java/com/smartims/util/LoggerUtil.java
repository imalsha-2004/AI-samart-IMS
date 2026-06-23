package com.smartims.util;

import java.io.IOException;
import java.io.PrintWriter;
import java.io.StringWriter;
import java.sql.Timestamp;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;
import java.util.logging.*;

public class LoggerUtil {

    private static final Logger LOGGER = Logger.getLogger("com.smartims");
    private static final String LOG_FORMAT = "[%1$tF %1$tT] [%2$s] [%3$s] %4$s %n";
    private static boolean initialized = false;

    static {
        initializeLogger();
    }

    private static void initializeLogger() {
        if (initialized) return;
        LOGGER.setLevel(Level.ALL);
        initialized = true;
    }

    public static void info(String message, Object... params) {
        LOGGER.info(formatMessage(message, params));
    }

    public static void warning(String message, Object... params) {
        LOGGER.warning(formatMessage(message, params));
    }

    public static void severe(String message, Object... params) {
        LOGGER.severe(formatMessage(message, params));
    }

    public static void error(String message, Throwable thrown) {
        LOGGER.log(Level.SEVERE, message, thrown);
    }

    public static void debug(String message, Object... params) {
        LOGGER.fine(formatMessage(message, params));
    }

    public static void logAction(String username, String action, String details) {
        info("ACTION | User: {} | Action: {} | Details: {}", username, action, details);
    }

    public static void logDatabaseQuery(String query, Object... params) {
        StringBuilder sb = new StringBuilder();
        sb.append("SQL: ").append(query);
        if (params.length > 0) {
            sb.append(" | Params: ");
            for (int i = 0; i < params.length; i++) {
                if (i > 0) sb.append(", ");
                sb.append(params[i] != null ? params[i].toString() : "NULL");
            }
        }
        LOGGER.fine(sb.toString());
    }

    public static void logSecurity(String message) {
        warning("SECURITY: {}", message);
    }

    private static String formatMessage(String message, Object... params) {
        if (params == null || params.length == 0) {
            return message;
        }
        String result = message;
        for (Object param : params) {
            String paramStr = param != null ? param.toString() : "null";
            result = result.replaceFirst("\\{\\}", java.util.regex.Matcher.quoteReplacement(paramStr));
        }
        return result;
    }

    private static String getStackTraceAsString(Throwable throwable) {
        StringWriter sw = new StringWriter();
        PrintWriter pw = new PrintWriter(sw);
        throwable.printStackTrace(pw);
        return sw.toString();
    }

    public static String getCurrentTimestamp() {
        return LocalDateTime.now().format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
    }
}
