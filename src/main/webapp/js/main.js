const App = {
  init() {
    this.restoreTheme();
    this.initSidebar();
    this.initCharts();
    this.initAnimations();
    this.initSearch();
    this.initDropdowns();
    this.startPolling();
  },

  /* ─── THEME ─── */
  restoreTheme() {
    const theme = localStorage.getItem('theme') || 'dark';
    document.documentElement.setAttribute('data-bs-theme', theme);
  },

  toggleTheme() {
    const current = document.documentElement.getAttribute('data-bs-theme');
    const next = current === 'dark' ? 'light' : 'dark';
    document.documentElement.setAttribute('data-bs-theme', next);
    localStorage.setItem('theme', next);
    this.updateChartTheme();
  },

  updateChartTheme() {
    if (typeof Chart === 'undefined') return;
    const isDark = document.documentElement.getAttribute('data-bs-theme') === 'dark';
    Chart.defaults.color = isDark ? 'rgba(255,255,255,0.6)' : 'rgba(0,0,0,0.6)';
    Chart.defaults.borderColor = isDark ? 'rgba(255,255,255,0.06)' : 'rgba(0,0,0,0.06)';
  },

  /* ─── SIDEBAR ─── */
  initSidebar() {
    this.sidebar = document.getElementById('sidebar');
    this.overlay = document.getElementById('sidebarOverlay');
    this.toggleBtn = document.getElementById('toggleSidebar');
    if (this.toggleBtn) {
      this.toggleBtn.addEventListener('click', () => this.toggleSidebar());
    }
    if (this.overlay) {
      this.overlay.addEventListener('click', () => this.closeSidebar());
    }
    const navLinks = document.querySelectorAll('.sidebar-nav a');
    navLinks.forEach(a => {
      a.addEventListener('click', () => {
        if (window.innerWidth <= 992) this.closeSidebar();
      });
    });
  },

  toggleSidebar() {
    if (window.innerWidth <= 992) {
      this.sidebar.classList.toggle('open');
      this.overlay.classList.toggle('show');
    } else {
      this.sidebar.classList.toggle('collapsed');
    }
  },

  closeSidebar() {
    this.sidebar.classList.remove('open');
    this.overlay.classList.remove('show');
  },

  /* ─── CHARTS ─── */
  initCharts() {
    this.setupRevenueChart();
    this.setupCategoryChart();
    this.setupSalesTrendChart();
    this.setupMonthlyChart();
    this.setupStockPieChart();
  },

  chartDefaults() {
    const isDark = document.documentElement.getAttribute('data-bs-theme') === 'dark';
    return {
      color: isDark ? 'rgba(255,255,255,0.5)' : 'rgba(0,0,0,0.5)',
      border: isDark ? 'rgba(255,255,255,0.06)' : 'rgba(0,0,0,0.06)',
      grid: isDark ? 'rgba(255,255,255,0.03)' : 'rgba(0,0,0,0.03)',
    };
  },

  checkElement(id) {
    const el = document.getElementById(id);
    return el ? el : null;
  },

  setupRevenueChart() {
    const canvas = this.checkElement('revenueChart');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    const d = this.chartDefaults();
    const gradient = ctx.createLinearGradient(0, 0, 0, 280);
    gradient.addColorStop(0, 'rgba(108,92,231,0.25)');
    gradient.addColorStop(1, 'rgba(108,92,231,0)');
    this.revenueChart = new Chart(ctx, {
      type: 'line',
      data: {
        labels: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'],
        datasets: [{
          label: 'Revenue',
          data: [4200, 3850, 5100, 4780, 6200, 7800, 6900],
          borderColor: '#6c5ce7',
          backgroundColor: gradient,
          fill: true,
          tension: 0.4,
          pointBackgroundColor: '#6c5ce7',
          pointBorderColor: '#fff',
          pointBorderWidth: 2,
          pointRadius: 4,
          pointHoverRadius: 6,
          borderWidth: 2,
        }]
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        plugins: { legend: { display: false } },
        scales: {
          x: {
            grid: { color: d.grid, drawBorder: false },
            ticks: { color: d.color, font: { size: 11 } }
          },
          y: {
            grid: { color: d.grid, drawBorder: false },
            ticks: { color: d.color, font: { size: 11 }, callback: v => '$' + v.toLocaleString() },
            beginAtZero: true
          }
        },
        interaction: { intersect: false, mode: 'index' }
      }
    });
  },

  setupCategoryChart() {
    const canvas = this.checkElement('categoryChart');
    if (!canvas) return;
    const d = this.chartDefaults();
    this.categoryChart = new Chart(canvas, {
      type: 'doughnut',
      data: {
        labels: ['Electronics', 'Clothing', 'Food', 'Office', 'Other'],
        datasets: [{
          data: [28, 22, 18, 14, 18],
          backgroundColor: ['#6c5ce7', '#00cec9', '#fdcb6e', '#ff7675', '#74b9ff'],
          borderWidth: 0,
        }]
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        plugins: {
          legend: {
            position: 'bottom',
            labels: { color: d.color, padding: 12, font: { size: 11 }, usePointStyle: true, pointStyle: 'circle' }
          }
        },
        cutout: '70%',
      }
    });
  },

  setupSalesTrendChart() {
    const canvas = this.checkElement('salesTrendChart');
    if (!canvas) return;
    const ctx = canvas.getContext('2d');
    const d = this.chartDefaults();
    const g1 = ctx.createLinearGradient(0, 0, 0, 200);
    g1.addColorStop(0, 'rgba(0,206,201,0.2)');
    g1.addColorStop(1, 'rgba(0,206,201,0)');
    this.salesTrendChart = new Chart(ctx, {
      type: 'line',
      data: {
        labels: ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'],
        datasets: [{
          label: 'This Year',
          data: [28, 35, 32, 40, 38, 45, 42, 50, 48, 52, 55, 58],
          borderColor: '#6c5ce7',
          backgroundColor: g1, fill: true, tension: 0.4,
          pointRadius: 3, pointHoverRadius: 5, borderWidth: 2,
        }, {
          label: 'Last Year',
          data: [22, 25, 28, 30, 32, 35, 33, 38, 36, 40, 42, 44],
          borderColor: 'rgba(255,255,255,0.15)',
          borderDash: [5, 5], borderWidth: 1.5,
          pointRadius: 2, pointHoverRadius: 4,
          fill: false,
        }]
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        plugins: {
          legend: {
            position: 'top',
            labels: { color: d.color, font: { size: 11 }, usePointStyle: true, pointStyle: 'circle' }
          }
        },
        scales: {
          x: { grid: { color: d.grid, drawBorder: false }, ticks: { color: d.color, font: { size: 10 } } },
          y: { grid: { color: d.grid, drawBorder: false }, ticks: { color: d.color, font: { size: 10 } }, beginAtZero: true }
        },
        interaction: { intersect: false, mode: 'index' }
      }
    });
  },

  setupMonthlyChart() {
    const canvas = this.checkElement('monthlyChart');
    if (!canvas) return;
    const d = this.chartDefaults();
    this.monthlyChart = new Chart(canvas, {
      type: 'bar',
      data: {
        labels: ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'],
        datasets: [{
          label: 'Revenue',
          data: [32000, 28000, 35000, 38000, 42000, 45000, 41000, 48000, 46000, 52000, 55000, 58000],
          backgroundColor: [
            '#6c5ce7', '#a29bfe', '#00cec9', '#81ecec',
            '#fdcb6e', '#e17055', '#ff7675', '#fd79a8',
            '#6c5ce7', '#74b9ff', '#0984e3', '#6c5ce7'
          ],
          borderRadius: 6, borderSkipped: false,
        }]
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        plugins: { legend: { display: false } },
        scales: {
          x: { grid: { display: false }, ticks: { color: d.color, font: { size: 10 } } },
          y: { grid: { color: d.grid, drawBorder: false }, ticks: { color: d.color, font: { size: 10 }, callback: v => '$' + (v/1000).toFixed(0) + 'k' }, beginAtZero: true }
        }
      }
    });
  },

  setupStockPieChart() {
    const canvas = this.checkElement('stockPieChart');
    if (!canvas) return;
    this.stockPieChart = new Chart(canvas, {
      type: 'pie',
      data: {
        labels: ['In Stock', 'Low Stock', 'Out of Stock', 'Overstock'],
        datasets: [{
          data: [42, 12, 5, 4],
          backgroundColor: ['#00b894', '#fdcb6e', '#ff7675', '#74b9ff'],
          borderWidth: 0,
        }]
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        plugins: {
          legend: { position: 'bottom', labels: { color: this.chartDefaults().color, padding: 12, font: { size: 11 }, usePointStyle: true } }
        }
      }
    });
  },

  /* ─── COUNTER ANIMATION ─── */
  animateCounter(el, target, duration = 1000) {
    const start = performance.now();
    const isCurrency = el.dataset.currency !== undefined;

    const update = (now) => {
      const elapsed = now - start;
      const progress = Math.min(elapsed / duration, 1);
      const eased = 1 - Math.pow(1 - progress, 3);
      const current = Math.floor(eased * target);

      el.textContent = isCurrency ? '$' + current.toLocaleString() : current.toLocaleString();

      if (progress < 1) requestAnimationFrame(update);
      else el.textContent = isCurrency ? '$' + target.toLocaleString() : target.toLocaleString();
    };
    requestAnimationFrame(update);
  },

  initAnimations() {
    const counters = document.querySelectorAll('[data-count]');
    counters.forEach(el => {
      const target = parseInt(el.dataset.count);
      if (!isNaN(target)) this.animateCounter(el, target);
    });
  },

  /* ─── SEARCH ─── */
  initSearch() {
    const searchInput = document.querySelector('.search-bar input');
    if (!searchInput) return;

    searchInput.addEventListener('input', (e) => {
      const q = e.target.value.toLowerCase();
      const rows = document.querySelectorAll('.table tbody tr');
      rows.forEach(row => {
        const text = row.textContent.toLowerCase();
        row.style.display = text.includes(q) ? '' : 'none';
      });
    });
  },

  /* ─── DROPDOWNS ─── */
  initDropdowns() {
    document.querySelectorAll('[data-confirm]').forEach(el => {
      el.addEventListener('click', (e) => {
        if (!confirm(el.dataset.confirm)) e.preventDefault();
      });
    });
  },

  /* ─── POLLING ─── */
  startPolling() {
    setInterval(() => this.checkNotifications(), 30000);
    setInterval(() => this.checkAlerts(), 30000);
    if (window.location.pathname.includes('dashboard') || window.location.pathname === '/') {
      setInterval(() => { this.checkNotifications(); this.checkAlerts(); }, 60000);
    }
  },

  checkNotifications() {
    const base = typeof CTX !== 'undefined' ? CTX : '';
    fetch(base + '/notifications?action=count')
      .then(r => r.json())
      .then(data => {
        const badge = document.getElementById('notifBadge');
        if (badge) {
          badge.textContent = data.count;
          badge.style.display = data.count > 0 ? 'inline' : 'none';
        }
      }).catch(() => {});
  },

  checkAlerts() {
    const base = typeof CTX !== 'undefined' ? CTX : '';
    fetch(base + '/alerts?action=count')
      .then(r => r.json())
      .then(data => {
        const badge = document.getElementById('alertBadge');
        if (badge) {
          badge.textContent = data.count;
          badge.style.display = data.count > 0 ? 'inline' : 'none';
        }
      }).catch(() => {});
  },

  /* ─── TOAST ─── */
  showToast(message, type = 'info') {
    const container = document.getElementById('toastContainer');
    const toast = document.createElement('div');
    const icons = { success: 'fa-check-circle', error: 'fa-times-circle', warning: 'fa-exclamation-circle', info: 'fa-info-circle' };
    const colors = { success: 'rgba(0,184,148,0.9)', error: 'rgba(255,118,117,0.9)', warning: 'rgba(253,203,110,0.9)', info: 'rgba(108,92,231,0.9)' };

    toast.style.cssText = `padding:12px 20px;border-radius:10px;background:${colors[type]||colors.info};color:#fff;font-size:13px;font-weight:500;backdrop-filter:blur(10px);box-shadow:0 8px 32px rgba(0,0,0,0.3);animation:fadeIn .3s;display:flex;align-items:center;gap:10px;min-width:200px;pointer-events:auto;`;
    toast.innerHTML = `<i class="fas ${icons[type]||icons.info}"></i><span>${message}</span>`;
    container.appendChild(toast);
    setTimeout(() => {
      toast.style.opacity = '0'; toast.style.transform = 'translateX(40px)';
      toast.style.transition = 'all 0.3s';
      setTimeout(() => toast.remove(), 300);
    }, 3000);
  },

  formatCurrency(amount) { return '$' + parseFloat(amount).toFixed(2); },
  formatDate(dateStr) {
    const d = new Date(dateStr);
    return d.toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric' });
  },
  formatDateTime(dateStr) {
    const d = new Date(dateStr);
    return d.toLocaleDateString('en-US', { year: 'numeric', month: 'short', day: 'numeric', hour: '2-digit', minute: '2-digit' });
  }
};

document.addEventListener('DOMContentLoaded', () => App.init());
