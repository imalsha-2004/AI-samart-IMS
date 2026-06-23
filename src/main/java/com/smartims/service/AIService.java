package com.smartims.service;

import com.smartims.dao.*;
import com.smartims.model.*;
import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.util.*;

public class AIService {
    private static final String FLASK_API_URL = "http://localhost:5000";

    public String getPrediction(int productId, String type) {
        try {
            URL url = new URL(FLASK_API_URL + "/predict/" + type + "/" + productId);
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(5000);

            int responseCode = conn.getResponseCode();
            if (responseCode == 200) {
                BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
                StringBuilder response = new StringBuilder();
                String line;
                while ((line = in.readLine()) != null) response.append(line);
                in.close();
                return response.toString();
            }
        } catch (Exception e) {
            // Fallback to DB predictions if Flask API is not available
            return getLocalPrediction(productId, type);
        }
        return null;
    }

    private String getLocalPrediction(int productId, String type) {
        AIPredictionDAO dao = new AIPredictionDAO();
        List<AIPrediction> preds = dao.getPredictionsByType(type);
        for (AIPrediction p : preds) {
            if (p.getProductId() == productId) {
                return p.getAnalysisResult();
            }
        }
        return "No prediction available";
    }

    public String chatWithBot(String message, int userId) {
        try {
            URL url = new URL(FLASK_API_URL + "/chat");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("POST");
            conn.setRequestProperty("Content-Type", "application/json");
            conn.setDoOutput(true);
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(5000);

            String escapedMsg = message.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n").replace("\r", "\\r").replace("\t", "\\t");
            String jsonInput = "{\"message\":\"" + escapedMsg + "\",\"user_id\":" + userId + "}";
            try (OutputStream os = conn.getOutputStream()) {
                byte[] input = jsonInput.getBytes("utf-8");
                os.write(input, 0, input.length);
            }

            int responseCode = conn.getResponseCode();
            if (responseCode == 200) {
                BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
                StringBuilder response = new StringBuilder();
                String line;
                while ((line = in.readLine()) != null) response.append(line);
                in.close();
                return response.toString();
            }
        } catch (Exception e) {
            return "{\"response\":\"I'm here to help! You can ask me about inventory, sales, or products.\",\"intent\":\"general\"}";
        }
        return "{\"response\":\"Sorry, I couldn't process your request.\",\"intent\":\"error\"}";
    }

    public int saveRestockPredictions() {
        try {
            URL url = new URL(FLASK_API_URL + "/predict/restock/all");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(30000);

            int responseCode = conn.getResponseCode();
            if (responseCode != 200) return 0;

            BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = in.readLine()) != null) response.append(line);
            in.close();

            String json = response.toString();
            AIPredictionDAO dao = new AIPredictionDAO();
            dao.deletePredictionsByType("restock");
            int count = 0;

            int arrStart = json.indexOf("\"predictions\"");
            if (arrStart < 0) return 0;
            arrStart = json.indexOf('[', arrStart);
            int arrEnd = json.lastIndexOf(']');
            if (arrStart < 0 || arrEnd < 0 || arrEnd <= arrStart) return 0;

            String content = json.substring(arrStart + 1, arrEnd);
            int depth = 0, objStart = -1;
            for (int i = 0; i < content.length(); i++) {
                char c = content.charAt(i);
                if (c == '{') { if (depth == 0) objStart = i; depth++; }
                else if (c == '}') {
                    depth--;
                    if (depth == 0 && objStart >= 0) {
                        AIPrediction p = parsePredictionJson(content.substring(objStart, i + 1));
                        if (p != null && dao.savePrediction(p)) count++;
                        objStart = -1;
                    }
                }
            }
            return count;
        } catch (Exception e) {
            return 0;
        }
    }

    private AIPrediction parsePredictionJson(String obj) {
        try {
            AIPrediction p = new AIPrediction();
            p.setProductId(extractInt(obj, "product_id"));
            p.setPredictionType("restock");
            p.setPredictedValue(extractDouble(obj, "predicted_weekly_demand"));
            p.setConfidenceScore(extractDouble(obj, "confidence"));
            p.setDaysRemaining(extractInt(obj, "days_remaining"));
            p.setRecommendedQty(extractInt(obj, "recommended_qty"));
            p.setAnalysisResult(extractString(obj, "message"));
            return p;
        } catch (Exception e) {
            return null;
        }
    }

    private int extractInt(String json, String key) {
        try {
            String search = "\"" + key + "\":";
            int start = json.indexOf(search);
            if (start < 0) return 0;
            start += search.length();
            while (start < json.length() && json.charAt(start) == ' ') start++;
            int end = start;
            while (end < json.length() && json.charAt(end) != ',' && json.charAt(end) != '}' && json.charAt(end) != ']') end++;
            return Integer.parseInt(json.substring(start, end).trim());
        } catch (Exception e) { return 0; }
    }

    private double extractDouble(String json, String key) {
        try {
            String search = "\"" + key + "\":";
            int start = json.indexOf(search);
            if (start < 0) return 0;
            start += search.length();
            while (start < json.length() && json.charAt(start) == ' ') start++;
            int end = start;
            while (end < json.length() && json.charAt(end) != ',' && json.charAt(end) != '}' && json.charAt(end) != ']') end++;
            return Double.parseDouble(json.substring(start, end).trim());
        } catch (Exception e) { return 0; }
    }

    private String extractString(String json, String key) {
        try {
            String search = "\"" + key + "\":";
            int start = json.indexOf(search);
            if (start < 0) return "";
            start += search.length();
            while (start < json.length() && json.charAt(start) == ' ') start++;
            if (start >= json.length() || json.charAt(start) != '"') return "";
            start++;
            StringBuilder val = new StringBuilder();
            for (int i = start; i < json.length(); i++) {
                char c = json.charAt(i);
                if (c == '\\' && i + 1 < json.length()) {
                    val.append(json.charAt(i + 1));
                    i++;
                } else if (c == '"') {
                    break;
                } else {
                    val.append(c);
                }
            }
            return val.toString();
        } catch (Exception e) { return ""; }
    }

    public int saveTrendPredictions() {
        try {
            URL url = new URL(FLASK_API_URL + "/analyze-trends");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(10000);
            conn.setReadTimeout(30000);

            int responseCode = conn.getResponseCode();
            if (responseCode != 200) return 0;

            BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
            StringBuilder response = new StringBuilder();
            String line;
            while ((line = in.readLine()) != null) response.append(line);
            in.close();

            String json = response.toString();
            AIPredictionDAO dao = new AIPredictionDAO();
            dao.deletePredictionsByType("trend");

            AIPrediction p = new AIPrediction();
            p.setProductId(1);
            p.setPredictionType("trend");
            p.setPredictedValue(extractDouble(json, "predicted_next_7_total"));
            p.setConfidenceScore(Math.min(1.0, extractDouble(json, "trend_strength")));
            p.setAnalysisResult("Trend: " + extractString(json, "trend_direction")
                + " | Total days: " + (int)extractDouble(json, "total_days")
                + " | Total revenue: $" + extractDouble(json, "total_revenue")
                + " | Avg daily: $" + extractDouble(json, "avg_daily_revenue")
                + " | Forecast next 7 days: $" + extractDouble(json, "predicted_next_7_total")
                + " | Weekend avg: $" + extractDouble(json, "weekend_avg")
                + " | Weekday avg: $" + extractDouble(json, "weekday_avg"));
            dao.savePrediction(p);
            return 1;
        } catch (Exception e) {
            return 0;
        }
    }

    public String analyzeStock() {
        try {
            URL url = new URL(FLASK_API_URL + "/analyze-stock");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(5000);
            conn.setReadTimeout(5000);

            int responseCode = conn.getResponseCode();
            if (responseCode == 200) {
                BufferedReader in = new BufferedReader(new InputStreamReader(conn.getInputStream()));
                StringBuilder response = new StringBuilder();
                String line;
                while ((line = in.readLine()) != null) response.append(line);
                in.close();
                return response.toString();
            }
        } catch (Exception e) {
            return getLocalStockAnalysis();
        }
        return null;
    }

    public byte[] generateReport() {
        try {
            URL url = new URL(FLASK_API_URL + "/report");
            HttpURLConnection conn = (HttpURLConnection) url.openConnection();
            conn.setRequestMethod("GET");
            conn.setConnectTimeout(30000);
            conn.setReadTimeout(60000);

            int responseCode = conn.getResponseCode();
            if (responseCode == 200) {
                ByteArrayOutputStream baos = new ByteArrayOutputStream();
                try (InputStream in = conn.getInputStream()) {
                    byte[] buf = new byte[4096];
                    int n;
                    while ((n = in.read(buf)) >= 0) baos.write(buf, 0, n);
                }
                return baos.toByteArray();
            }
        } catch (Exception e) {
            // Fallback handled by caller
        }
        return null;
    }

    private String getLocalStockAnalysis() {
        InventoryDAO invDAO = new InventoryDAO();
        SalesDAO salesDAO = new SalesDAO();
        List<Inventory> allInv = invDAO.findAll();
        int totalSales = salesDAO.getTotalCount();
        StringBuilder analysis = new StringBuilder("{");
        analysis.append("\"total_products\":").append(allInv.size()).append(",");
        analysis.append("\"total_sales\":").append(totalSales).append(",");

        List<Inventory> lowStock = invDAO.findLowStock();
        List<Inventory> overstock = invDAO.findOverstock();
        analysis.append("\"low_stock_count\":").append(lowStock.size()).append(",");
        analysis.append("\"overstock_count\":").append(overstock.size()).append(",");

        analysis.append("\"fast_moving\":[");
        boolean first = true;
        for (int i = 0; i < Math.min(5, allInv.size()); i++) {
            if (!first) analysis.append(",");
            Inventory inv = allInv.get(i);
            analysis.append("{\"name\":\"").append(inv.getProductName()).append("\",\"sales\":")
                    .append(totalSales / Math.max(allInv.size(), 1)).append("}");
            first = false;
        }
        analysis.append("],\"slow_moving\":[");
        analysis.append("]}");
        return analysis.toString();
    }
}
