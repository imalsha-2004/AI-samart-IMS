package com.smartims.service;

import com.smartims.dao.CategoryDAO;
import com.smartims.exception.AppException;
import com.smartims.model.Category;
import java.util.List;
import java.util.Optional;

public class CategoryService {

    private final CategoryDAO categoryDAO = new CategoryDAO();

    public List<Category> getAllCategories() {
        return categoryDAO.findAll();
    }

    public Optional<Category> getCategoryById(int id) {
        return categoryDAO.findById(id);
    }

    public int saveCategory(Category category) {
        return categoryDAO.save(category);
    }

    public boolean updateCategory(Category category) {
        return categoryDAO.update(category);
    }

    public boolean deleteCategory(int id) {
        return categoryDAO.delete(id);
    }
}
