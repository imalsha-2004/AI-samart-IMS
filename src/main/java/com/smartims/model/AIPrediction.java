package com.smartims.model;

import java.sql.Timestamp;

public class AIPrediction {
    private int predictionId;
    private int productId;
    private String productName;
    private String predictionType;
    private double predictedValue;
    private double confidenceScore;
    private Integer daysRemaining;
    private Integer recommendedQty;
    private String analysisResult;
    private Timestamp predictionDate;

    public AIPrediction() {}

    public int getPredictionId() { return predictionId; }
    public void setPredictionId(int predictionId) { this.predictionId = predictionId; }
    public int getProductId() { return productId; }
    public void setProductId(int productId) { this.productId = productId; }
    public String getProductName() { return productName; }
    public void setProductName(String productName) { this.productName = productName; }
    public String getPredictionType() { return predictionType; }
    public void setPredictionType(String predictionType) { this.predictionType = predictionType; }
    public double getPredictedValue() { return predictedValue; }
    public void setPredictedValue(double predictedValue) { this.predictedValue = predictedValue; }
    public double getConfidenceScore() { return confidenceScore; }
    public void setConfidenceScore(double confidenceScore) { this.confidenceScore = confidenceScore; }
    public Integer getDaysRemaining() { return daysRemaining; }
    public void setDaysRemaining(Integer daysRemaining) { this.daysRemaining = daysRemaining; }
    public Integer getRecommendedQty() { return recommendedQty; }
    public void setRecommendedQty(Integer recommendedQty) { this.recommendedQty = recommendedQty; }
    public String getAnalysisResult() { return analysisResult; }
    public void setAnalysisResult(String analysisResult) { this.analysisResult = analysisResult; }
    public Timestamp getPredictionDate() { return predictionDate; }
    public void setPredictionDate(Timestamp predictionDate) { this.predictionDate = predictionDate; }
}
