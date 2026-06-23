package com.smartims.service;

import com.smartims.dao.UserDAO;
import com.smartims.exception.AppException;
import com.smartims.model.User;
import com.smartims.util.PasswordUtil;
import com.smartims.util.ValidationUtil;
import java.util.List;
import java.util.Optional;

public class UserService {

    private final UserDAO userDAO = new UserDAO();

    public Optional<User> authenticate(String username, String password) {
        if (ValidationUtil.isNullOrEmpty(username) || ValidationUtil.isNullOrEmpty(password)) {
            throw new AppException(AppException.ErrorCode.AUTH_INVALID_CREDENTIALS,
                "Username and password are required.");
        }

        String hashedPassword = PasswordUtil.hashPassword(password);
        return userDAO.authenticate(username, hashedPassword);
    }

    public List<User> getAllUsers() {
        return userDAO.findAll();
    }

    public Optional<User> getUserById(int id) {
        return userDAO.findById(id);
    }

    public int saveUser(User user) {
        // Validate
        if (!ValidationUtil.isValidLength(user.getFullName(), 2, 100)) {
            throw new AppException(AppException.ErrorCode.VALIDATION_MISSING_FIELD,
                "Full name must be between 2 and 100 characters.");
        }
        if (!ValidationUtil.isValidEmail(user.getEmail())) {
            throw new AppException(AppException.ErrorCode.VALIDATION_INVALID_EMAIL, "Invalid email format.");
        }

        // Check password strength for new users
        if (user.getUserId() == 0 && !PasswordUtil.isStrongPassword(user.getPassword())) {
            throw new AppException(AppException.ErrorCode.VALIDATION_FAILED,
                "Password must be at least 8 characters with uppercase, lowercase, digit, and special character.");
        }

        // Hash password
        user.setPassword(PasswordUtil.hashPassword(user.getPassword()));

        return userDAO.save(user);
    }

    public boolean updateUser(User user) {
        return userDAO.update(user);
    }

    public boolean setPassword(int userId, String newPassword) {
        return userDAO.changePassword(userId, PasswordUtil.hashPassword(newPassword));
    }

    public boolean deleteUser(int userId) {
        return userDAO.delete(userId);
    }

    public boolean changePassword(int userId, String currentPassword, String newPassword) {
        Optional<User> user = userDAO.findById(userId);
        if (user.isEmpty()) {
            throw new AppException(AppException.ErrorCode.DB_NOT_FOUND, "User not found.");
        }

        if (!PasswordUtil.verifyPassword(currentPassword, user.get().getPassword())) {
            throw new AppException(AppException.ErrorCode.AUTH_INVALID_CREDENTIALS, "Current password is incorrect.");
        }

        if (!PasswordUtil.isStrongPassword(newPassword)) {
            throw new AppException(AppException.ErrorCode.VALIDATION_FAILED,
                "New password must be at least 8 characters with uppercase, lowercase, digit, and special character.");
        }

        return userDAO.changePassword(userId, PasswordUtil.hashPassword(newPassword));
    }
}
