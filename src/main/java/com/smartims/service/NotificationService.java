package com.smartims.service;

import com.smartims.dao.NotificationDAO;
import com.smartims.exception.AppException;
import com.smartims.model.Notification;
import java.util.List;

public class NotificationService {

    private final NotificationDAO notificationDAO = new NotificationDAO();

    public List<Notification> getNotificationsByUser(int userId) {
        return notificationDAO.findByUser(userId);
    }

    public int getUnreadNotificationCount(int userId) {
        return notificationDAO.getUnreadCount(userId);
    }

    public boolean markNotificationAsRead(int notificationId) {
        return notificationDAO.markAsRead(notificationId);
    }

    public boolean markAllNotificationsAsRead(int userId) {
        return notificationDAO.markAllAsRead(userId);
    }
}
