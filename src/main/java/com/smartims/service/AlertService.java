package com.smartims.service;

import com.smartims.dao.AlertDAO;
import com.smartims.exception.AppException;
import com.smartims.model.Alert;
import java.util.List;

public class AlertService {

    private final AlertDAO alertDAO = new AlertDAO();

    public List<Alert> getAllAlerts() {
        return alertDAO.findAll();
    }

    public boolean markAlertAsRead(int alertId) {
        return alertDAO.markAsRead(alertId);
    }

    public boolean markAllAlertsAsRead() {
        return alertDAO.markAllAsRead();
    }

    public List<Alert> getAlertsByType(String type) {
        return alertDAO.findByType(type);
    }

    public int getUnreadCount() {
        return alertDAO.getUnreadCount();
    }
}
