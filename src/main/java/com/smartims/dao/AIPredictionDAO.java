package com.smartims.dao;

import com.smartims.model.AIPrediction;
import com.smartims.util.DBConnection;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class AIPredictionDAO {

    public List<AIPrediction> getPredictionsByType(String type) {
        List<AIPrediction> list = new ArrayList<>();
        String sql = "SELECT a.*, p.name as product_name FROM ai_predictions a " +
                     "LEFT JOIN products p ON a.product_id = p.product_id " +
                     "WHERE a.prediction_type = ? ORDER BY a.prediction_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, type);
            try (ResultSet rs = stmt.executeQuery()) {
                while (rs.next()) list.add(extractPrediction(rs));
            }
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public List<AIPrediction> getAllPredictions() {
        List<AIPrediction> list = new ArrayList<>();
        String sql = "SELECT a.*, p.name as product_name FROM ai_predictions a " +
                     "LEFT JOIN products p ON a.product_id = p.product_id ORDER BY a.prediction_date DESC";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            while (rs.next()) list.add(extractPrediction(rs));
        } catch (SQLException e) {
            e.printStackTrace();
        }
        return list;
    }

    public boolean savePrediction(AIPrediction pred) {
        String sql = "INSERT INTO ai_predictions (product_id, prediction_type, predicted_value, confidence_score, " +
                     "days_remaining, recommended_qty, analysis_result) VALUES (?, ?, ?, ?, ?, ?, ?)";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setInt(1, pred.getProductId());
            stmt.setString(2, pred.getPredictionType());
            stmt.setDouble(3, pred.getPredictedValue());
            stmt.setDouble(4, pred.getConfidenceScore());
            if (pred.getDaysRemaining() != null) stmt.setInt(5, pred.getDaysRemaining());
            else stmt.setNull(5, Types.INTEGER);
            if (pred.getRecommendedQty() != null) stmt.setInt(6, pred.getRecommendedQty());
            else stmt.setNull(6, Types.INTEGER);
            stmt.setString(7, pred.getAnalysisResult());
            return stmt.executeUpdate() > 0;
        } catch (SQLException e) {
            e.printStackTrace();
            return false;
        }
    }

    public int deletePredictionsByType(String type) {
        String sql = "DELETE FROM ai_predictions WHERE prediction_type = ?";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {
            stmt.setString(1, type);
            return stmt.executeUpdate();
        } catch (SQLException e) {
            e.printStackTrace();
            return 0;
        }
    }

    public int getPredictionCount() {
        String sql = "SELECT COUNT(*) FROM ai_predictions";
        try (Connection conn = DBConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {
            if (rs.next()) return rs.getInt(1);
        } catch (SQLException e) { e.printStackTrace(); }
        return 0;
    }

    private AIPrediction extractPrediction(ResultSet rs) throws SQLException {
        AIPrediction p = new AIPrediction();
        p.setPredictionId(rs.getInt("prediction_id"));
        p.setProductId(rs.getInt("product_id"));
        p.setProductName(rs.getString("product_name"));
        p.setPredictionType(rs.getString("prediction_type"));
        p.setPredictedValue(rs.getDouble("predicted_value"));
        p.setConfidenceScore(rs.getDouble("confidence_score"));
        p.setDaysRemaining(rs.getObject("days_remaining") != null ? rs.getInt("days_remaining") : null);
        p.setRecommendedQty(rs.getObject("recommended_qty") != null ? rs.getInt("recommended_qty") : null);
        p.setAnalysisResult(rs.getString("analysis_result"));
        p.setPredictionDate(rs.getTimestamp("prediction_date"));
        return p;
    }
}
