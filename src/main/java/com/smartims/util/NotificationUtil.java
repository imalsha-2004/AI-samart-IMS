package com.smartims.util;

import com.smartims.dao.AlertDAO;
import com.smartims.dao.NotificationDAO;
import com.smartims.model.Alert;
import com.smartims.model.Notification;
import com.smartims.model.User;
import jakarta.servlet.http.HttpSession;
import java.util.List;

public class NotificationUtil {

    private static final NotificationDAO notificationDAO = new NotificationDAO();
    private static final AlertDAO alertDAO = new AlertDAO();

    public static void notify(HttpSession session, String title, String message, String type) {
        User user = (User) session.getAttribute("user");
        if (user == null) return;
        Notification note = new Notification();
        note.setUserId(user.getUserId());
        note.setTitle(title);
        note.setMessage(message);
        note.setType(type);
        notificationDAO.save(note);
        session.setAttribute("toast_msg", message);
        session.setAttribute("toast_type", type);
    }

    public static void notifyAllUsers(String title, String message, String type) {
        Notification note = new Notification();
        note.setUserId(0);
        note.setTitle(title);
        note.setMessage(message);
        note.setType(type);
        notificationDAO.save(note);
    }

    public static void notifyError(HttpSession session, String title, String message) {
        Notification note = new Notification();
        User user = (User) session.getAttribute("user");
        if (user == null) return;
        note.setUserId(user.getUserId());
        note.setTitle(title);
        note.setMessage(message);
        note.setType("error");
        notificationDAO.save(note);
        session.setAttribute("toast_msg", message);
        session.setAttribute("toast_type", "error");
    }

    public static void createAlert(Integer productId, String type, String message, String severity) {
        Alert alert = new Alert();
        alert.setProductId(productId);
        alert.setType(type);
        alert.setMessage(message);
        alert.setSeverity(severity);
        alertDAO.save(alert);
    }

    public static void notifyProductCreated(HttpSession session, String productName) {
        notify(session, "Product Created",
            "New product \"" + productName + "\" has been added successfully.", "success");
    }

    public static void notifyProductUpdated(HttpSession session, String productName) {
        notify(session, "Product Updated",
            "Product \"" + productName + "\" has been updated successfully.", "info");
    }

    public static void notifyProductDeleted(HttpSession session, String productName) {
        notify(session, "Product Deleted",
            "Product \"" + productName + "\" has been removed from the system.", "warning");
    }

    public static void notifyStockAdded(HttpSession session, String productName, int quantity) {
        notify(session, "Stock Added",
            quantity + " units added to \"" + productName + "\".", "success");
    }

    public static void notifyStockUpdated(HttpSession session, String productName, int newQuantity) {
        notify(session, "Stock Updated",
            "Stock for \"" + productName + "\" set to " + newQuantity + " units.", "info");
    }

    public static void notifySaleCreated(HttpSession session, String invoiceNumber, double amount) {
        notify(session, "Sale Completed",
            "Sale " + invoiceNumber + " for $" + String.format("%.2f", amount) + " completed.", "success");
    }

    public static void notifyCategoryCreated(HttpSession session, String categoryName) {
        notify(session, "Category Created",
            "Category \"" + categoryName + "\" has been added.", "success");
    }

    public static void notifyCategoryDeleted(HttpSession session, String categoryName) {
        notify(session, "Category Deleted",
            "Category \"" + categoryName + "\" has been removed.", "warning");
    }
}
