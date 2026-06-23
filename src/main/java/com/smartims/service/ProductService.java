package com.smartims.service;

import com.smartims.dao.*;
import com.smartims.exception.AppException;
import com.smartims.model.*;
import com.smartims.util.ValidationUtil;
import java.util.List;
import java.util.Optional;

public class ProductService {

    private final ProductDAO productDAO = new ProductDAO();
    private final CategoryDAO categoryDAO = new CategoryDAO();
    private final InventoryDAO inventoryDAO = new InventoryDAO();

    public List<Product> getAllProducts() {
        return productDAO.findAll();
    }

    public Optional<Product> getProductById(int id) {
        return productDAO.findById(id);
    }

    public Optional<Product> getProductByBarcode(String barcode) {
        return productDAO.findByBarcode(barcode);
    }

    public List<Product> searchProducts(String keyword) {
        if (keyword == null || keyword.trim().isEmpty()) {
            return productDAO.findAll();
        }
        return productDAO.search(keyword);
    }

    public int saveProduct(Product product) {
        ValidationUtil.ValidationResult result = ValidationUtil.validateProduct(
            product.getName(), product.getUnitPrice(), product.getCostPrice(), product.getReorderLevel());
        if (!result.isValid()) {
            throw new AppException(AppException.ErrorCode.VALIDATION_FAILED, result.getErrorSummary());
        }

        // Check barcode uniqueness
        if (product.getBarcode() != null && !product.getBarcode().isEmpty()) {
            Optional<Product> existing = productDAO.findByBarcode(product.getBarcode());
            if (existing.isPresent() && existing.get().getProductId() != product.getProductId()) {
                throw new AppException(AppException.ErrorCode.DB_DUPLICATE_ENTRY,
                    "A product with barcode " + product.getBarcode() + " already exists.");
            }
        }

        return productDAO.save(product);
    }

    public boolean updateProduct(Product product) {
        ValidationUtil.ValidationResult result = ValidationUtil.validateProduct(
            product.getName(), product.getUnitPrice(), product.getCostPrice(), product.getReorderLevel());
        if (!result.isValid()) {
            throw new AppException(AppException.ErrorCode.VALIDATION_FAILED, result.getErrorSummary());
        }
        return productDAO.update(product);
    }

    public boolean deleteProduct(int id) {
        return productDAO.softDelete(id);
    }

    public List<Category> getAllCategories() {
        return categoryDAO.findAll();
    }

    public int getProductCount() {
        return productDAO.countActive();
    }

    public double getTotalStockValue() {
        return productDAO.getTotalStockValue();
    }
}
