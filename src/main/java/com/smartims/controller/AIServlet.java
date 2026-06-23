package com.smartims.controller;

import com.smartims.dao.*;
import com.smartims.model.*;
import com.smartims.service.AIService;
import com.smartims.util.NotificationUtil;
import java.io.IOException;
import java.io.OutputStream;
import java.util.List;
import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

@WebServlet("/ai")
public class AIServlet extends HttpServlet {
    private static final long serialVersionUID = 1L;
    private AIService aiService = new AIService();
    private AIPredictionDAO predictionDAO = new AIPredictionDAO();
    private ProductDAO productDAO = new ProductDAO();

    protected void doGet(HttpServletRequest req, HttpServletResponse res) throws ServletException, IOException {
        HttpSession session = req.getSession(false);
        if (session == null || session.getAttribute("user") == null) {
            res.sendRedirect("login");
            return;
        }

        String action = req.getParameter("action");
        if ("dashboard".equals(action) || action == null) {
            List<AIPrediction> restockPreds = predictionDAO.getPredictionsByType("restock");
            List<AIPrediction> trendPreds = predictionDAO.getPredictionsByType("trend");
            List<AIPrediction> stockAnalysis = predictionDAO.getPredictionsByType("stock_analysis");
            List<Product> products = productDAO.findAll();

            req.setAttribute("restockPredictions", restockPreds);
            req.setAttribute("trendPredictions", trendPreds);
            req.setAttribute("stockAnalysis", stockAnalysis);
            req.setAttribute("products", products);
            req.getRequestDispatcher("ai-dashboard.jsp").forward(req, res);
        } else if ("predict".equals(action)) {
            int productId = Integer.parseInt(req.getParameter("productId"));
            String type = req.getParameter("type");
            String result = aiService.getPrediction(productId, type);
            res.setContentType("application/json");
            res.getWriter().write(result != null ? result : "{\"error\":\"No prediction available\"}");
        } else if ("chat".equals(action)) {
            String message = req.getParameter("message");
            User user = (User) session.getAttribute("user");
            String response = aiService.chatWithBot(message, user.getUserId());
            res.setContentType("application/json");
            res.getWriter().write(response);
        } else if ("analyze-stock".equals(action)) {
            String analysis = aiService.analyzeStock();
            res.setContentType("application/json");
            res.getWriter().write(analysis != null ? analysis : "{}");
        } else if ("generate-predictions".equals(action)) {
            int restockCount = aiService.saveRestockPredictions();
            int trendCount = aiService.saveTrendPredictions();
            List<AIPrediction> allPreds = predictionDAO.getAllPredictions();
            req.setAttribute("predictions", allPreds);
            String msg = "Generated " + restockCount + " restock predictions" + (trendCount > 0 ? " and trend forecast." : ".");
            req.setAttribute("success", msg);
            NotificationUtil.notify(session, "Predictions Generated", msg, "success");
            req.getRequestDispatcher("predictions.jsp").forward(req, res);
        } else if ("predictions".equals(action)) {
            List<AIPrediction> allPreds = predictionDAO.getAllPredictions();
            req.setAttribute("predictions", allPreds);
            req.getRequestDispatcher("predictions.jsp").forward(req, res);
        } else if ("report".equals(action)) {
            byte[] pdf = aiService.generateReport();
            if (pdf != null) {
                res.setContentType("application/pdf");
                res.setHeader("Content-Disposition", "attachment; filename=\"inventory_report.pdf\"");
                res.setContentLength(pdf.length);
                try (OutputStream os = res.getOutputStream()) {
                    os.write(pdf);
                }
            } else {
                res.setContentType("application/json");
                res.getWriter().write("{\"error\":\"Failed to generate report. Check that the AI backend is running.\"}");
            }
        }
    }
}
