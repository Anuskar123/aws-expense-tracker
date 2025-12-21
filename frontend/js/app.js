/**
 * Expense Tracker Frontend Application
 * Handles all user interactions and API communication
 */

// Configuration
const CONFIG = {
    // Update this with your API endpoint
    API_URL: 'https://pomm3yape7.execute-api.us-east-1.amazonaws.com/prod',
    // Update this with your API key
    API_KEY: 'expense-tracker-demo-key-2025'
};

// State management
let expenses = [];
let editingExpenseId = null;

// DOM Elements
const elements = {
    form: document.getElementById('expenseForm'),
    amountInput: document.getElementById('amount'),
    categoryInput: document.getElementById('category'),
    descriptionInput: document.getElementById('description'),
    dateInput: document.getElementById('expenseDate'),
    submitBtn: document.getElementById('submitBtn'),
    cancelBtn: document.getElementById('cancelBtn'),
    filterCategory: document.getElementById('filterCategory'),
    expensesList: document.getElementById('expensesList'),
    loadingIndicator: document.getElementById('loadingIndicator'),
    errorMessage: document.getElementById('errorMessage'),
    emptyState: document.getElementById('emptyState'),
    totalExpenses: document.getElementById('totalExpenses'),
    totalAmount: document.getElementById('totalAmount'),
    totalCategories: document.getElementById('totalCategories')
};

// Initialize app
document.addEventListener('DOMContentLoaded', () => {
    // Set default date to today
    elements.dateInput.valueAsDate = new Date();
    
    // Load expenses
    loadExpenses();
    
    // Event listeners
    elements.form.addEventListener('submit', handleFormSubmit);
    elements.cancelBtn.addEventListener('click', cancelEdit);
    elements.filterCategory.addEventListener('change', handleFilter);
});

/**
 * Show loading indicator
 */
function showLoading() {
    elements.loadingIndicator.style.display = 'flex';
    elements.expensesList.style.display = 'none';
    elements.emptyState.style.display = 'none';
}

/**
 * Hide loading indicator
 */
function hideLoading() {
    elements.loadingIndicator.style.display = 'none';
}

/**
 * Show error message
 */
function showError(message) {
    elements.errorMessage.textContent = message;
    elements.errorMessage.style.display = 'block';
    setTimeout(() => {
        elements.errorMessage.style.display = 'none';
    }, 5000);
}

/**
 * API call helper
 */
async function apiCall(endpoint, options = {}) {
    try {
        const response = await fetch(`${CONFIG.API_URL}${endpoint}`, {
            ...options,
            headers: {
                'Content-Type': 'application/json',
                'X-Api-Key': CONFIG.API_KEY,
                ...options.headers
            }
        });
        
        const data = await response.json();
        
        if (!response.ok) {
            throw new Error(data.message || 'API request failed');
        }
        
        return data;
    } catch (error) {
        console.error('API Error:', error);
        throw error;
    }
}

/**
 * Load all expenses
 */
async function loadExpenses(category = '') {
    showLoading();
    
    try {
        const endpoint = category ? `/expenses?category=${encodeURIComponent(category)}` : '/expenses';
        const response = await apiCall(endpoint);
        
        expenses = response.data || [];
        renderExpenses();
        updateSummary(response.summary);
        
    } catch (error) {
        showError('Failed to load expenses. Please check your API configuration.');
        console.error('Load error:', error);
    } finally {
        hideLoading();
    }
}

/**
 * Render expenses list
 */
function renderExpenses() {
    if (expenses.length === 0) {
        elements.expensesList.style.display = 'none';
        elements.emptyState.style.display = 'flex';
        return;
    }
    
    elements.emptyState.style.display = 'none';
    elements.expensesList.style.display = 'grid';
    
    elements.expensesList.innerHTML = expenses.map(expense => {
        const date = new Date(expense.expense_date);
        const formattedDate = date.toLocaleDateString('en-US', { 
            year: 'numeric', 
            month: 'short', 
            day: 'numeric' 
        });
        
        const categoryIcons = {
            'Food': '🍔',
            'Transport': '🚗',
            'Shopping': '🛍️',
            'Entertainment': '🎬',
            'Bills': '💡',
            'Healthcare': '🏥',
            'Education': '📚',
            'Other': '📦'
        };
        
        return `
            <div class="expense-card" data-id="${expense.id}">
                <div class="expense-header">
                    <div class="expense-category">
                        <span class="category-icon">${categoryIcons[expense.category] || '📦'}</span>
                        <span class="category-name">${expense.category}</span>
                    </div>
                    <div class="expense-amount">रू ${parseFloat(expense.amount).toFixed(2)}</div>
                </div>
                
                <div class="expense-body">
                    <p class="expense-description">${expense.description || 'No description'}</p>
                    <p class="expense-date">📅 ${formattedDate}</p>
                </div>
                
                <div class="expense-actions">
                    <button class="btn-icon" onclick="editExpense(${expense.id})" title="Edit">
                        ✏️
                    </button>
                    <button class="btn-icon" onclick="deleteExpense(${expense.id})" title="Delete">
                        🗑️
                    </button>
                </div>
            </div>
        `;
    }).join('');
}

/**
 * Update summary statistics
 */
function updateSummary(summary) {
    if (summary) {
        elements.totalExpenses.textContent = summary.total_expenses || 0;
        elements.totalAmount.textContent = `रू ${parseFloat(summary.total_amount || 0).toFixed(2)}`;
        elements.totalCategories.textContent = summary.categories?.length || 0;
    }
}

/**
 * Handle form submission
 */
async function handleFormSubmit(e) {
    e.preventDefault();
    
    const expenseData = {
        amount: parseFloat(elements.amountInput.value),
        category: elements.categoryInput.value,
        description: elements.descriptionInput.value.trim(),
        expense_date: elements.dateInput.value
    };
    
    try {
        elements.submitBtn.disabled = true;
        elements.submitBtn.innerHTML = '<span class="spinner-small"></span> Saving...';
        
        if (editingExpenseId) {
            // Update existing expense
            const response = await apiCall(`/expenses/${editingExpenseId}`, {
                method: 'PUT',
                body: JSON.stringify(expenseData)
            });
            
            // Update in local state
            const index = expenses.findIndex(e => e.id === editingExpenseId);
            if (index !== -1) {
                expenses[index] = {
                    ...expenses[index],
                    ...expenseData,
                    updated_at: new Date().toISOString()
                };
            }
            
            showSuccess('Expense updated successfully! ✅');
        } else {
            // Create new expense
            const response = await apiCall('/expenses', {
                method: 'POST',
                body: JSON.stringify(expenseData)
            });
            
            // Add to local state
            const newExpense = {
                id: response.data?.id || Date.now(),
                ...expenseData,
                created_at: new Date().toISOString()
            };
            expenses.unshift(newExpense); // Add to beginning
            
            showSuccess('Expense added successfully! ✅');
        }
        
        // Re-render and update summary
        renderExpenses();
        const summary = {
            total_expenses: expenses.length,
            total_amount: expenses.reduce((sum, exp) => sum + parseFloat(exp.amount), 0),
            categories: [...new Set(expenses.map(exp => exp.category))]
        };
        updateSummary(summary);
        
        // Reset form
        resetForm();
        
    } catch (error) {
        showError(error.message || 'Failed to save expense');
    } finally {
        elements.submitBtn.disabled = false;
        elements.submitBtn.innerHTML = '<span class="btn-icon">💾</span> Add Expense';
    }
}

/**
 * Edit expense
 */
async function editExpense(id) {
    const expense = expenses.find(e => e.id === id);
    if (!expense) return;
    
    // Populate form
    elements.amountInput.value = expense.amount;
    elements.categoryInput.value = expense.category;
    elements.descriptionInput.value = expense.description || '';
    elements.dateInput.value = expense.expense_date.split('T')[0];
    
    // Update UI
    editingExpenseId = id;
    elements.submitBtn.innerHTML = '<span class="btn-icon">💾</span> Update Expense';
    elements.cancelBtn.style.display = 'inline-block';
    
    // Scroll to form
    elements.form.scrollIntoView({ behavior: 'smooth' });
}

/**
 * Delete expense
 */
async function deleteExpense(id) {
    if (!confirm('Are you sure you want to delete this expense?')) {
        return;
    }
    
    try {
        await apiCall(`/expenses/${id}`, { method: 'DELETE' });
        showSuccess('Expense deleted successfully! ✅');
        
        // Remove from local state instead of reloading from API
        expenses = expenses.filter(exp => exp.id !== id);
        renderExpenses();
        
        // Update summary
        const summary = {
            total_expenses: expenses.length,
            total_amount: expenses.reduce((sum, exp) => sum + parseFloat(exp.amount), 0),
            categories: [...new Set(expenses.map(exp => exp.category))]
        };
        updateSummary(summary);
    } catch (error) {
        showError('Failed to delete expense');
    }
}

/**
 * Cancel edit mode
 */
function cancelEdit() {
    resetForm();
}

/**
 * Reset form
 */
function resetForm() {
    elements.form.reset();
    elements.dateInput.valueAsDate = new Date();
    editingExpenseId = null;
    elements.submitBtn.innerHTML = '<span class="btn-icon">💾</span> Add Expense';
    elements.cancelBtn.style.display = 'none';
}

/**
 * Handle filter change
 */
function handleFilter() {
    loadExpenses(elements.filterCategory.value);
}

/**
 * Show success message
 */
function showSuccess(message) {
    // Create toast notification
    const toast = document.createElement('div');
    toast.className = 'toast toast-success';
    toast.textContent = message;
    document.body.appendChild(toast);
    
    setTimeout(() => {
        toast.classList.add('show');
    }, 100);
    
    setTimeout(() => {
        toast.classList.remove('show');
        setTimeout(() => toast.remove(), 300);
    }, 3000);
}

// Make functions globally accessible
window.editExpense = editExpense;
window.deleteExpense = deleteExpense;
