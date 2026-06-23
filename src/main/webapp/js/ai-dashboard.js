function sendChatMessage() {
  const input = document.getElementById('chatInput');
  const container = document.getElementById('chatContainer');
  const msg = input.value.trim();
  if (!msg) return;
  container.innerHTML += `
    <div class="chat-msg user">
      <div style="width:28px;height:28px;border-radius:8px;background:var(--accent);display:flex;align-items:center;justify-content:center;font-size:12px;color:#fff;flex-shrink:0"><i class="fas fa-user"></i></div>
      <div class="bubble">${escapeHtml(msg)}</div>
    </div>`;
  input.value = '';
  container.scrollTop = container.scrollHeight;
  const sendBtn = document.getElementById('sendBtn');
  if (sendBtn) { sendBtn.disabled = true; sendBtn.innerHTML = '<span class="spinner-border spinner-border-sm"></span>'; }
  const typingDiv = document.createElement('div');
  typingDiv.className = 'chat-msg bot';
  typingDiv.id = 'typingIndicator';
  typingDiv.innerHTML = `
    <div style="width:28px;height:28px;border-radius:8px;background:var(--accent);display:flex;align-items:center;justify-content:center;font-size:12px;color:#fff;flex-shrink:0"><i class="fas fa-robot"></i></div>
    <div class="bubble"><span class="typing-dots"><span>.</span><span>.</span><span>.</span></span></div>`;
  container.appendChild(typingDiv);
  container.scrollTop = container.scrollHeight;
  const baseUrl = typeof CTX !== 'undefined' ? CTX : '';
  fetch(baseUrl + '/ai?action=chat&message=' + encodeURIComponent(msg))
    .then(r => r.text())
    .then(text => {
      const typingEl = document.getElementById('typingIndicator');
      if (typingEl) typingEl.remove();
      let response = 'Sorry, I could not process that. Please try rephrasing your question.';
      try { const data = JSON.parse(text); response = data.response || response; } catch(e) {}
      container.innerHTML += `
        <div class="chat-msg bot">
          <div style="width:28px;height:28px;border-radius:8px;background:var(--accent);display:flex;align-items:center;justify-content:center;font-size:12px;color:#fff;flex-shrink:0"><i class="fas fa-robot"></i></div>
          <div class="bubble">${escapeHtml(response)}</div>
        </div>`;
      container.scrollTop = container.scrollHeight;
    })
    .catch(() => {
      const typingEl = document.getElementById('typingIndicator');
      if (typingEl) typingEl.remove();
      container.innerHTML += `
        <div class="chat-msg bot">
          <div style="width:28px;height:28px;border-radius:8px;background:var(--accent);display:flex;align-items:center;justify-content:center;font-size:12px;color:#fff;flex-shrink:0"><i class="fas fa-robot"></i></div>
          <div class="bubble">Service unavailable. The AI backend may be starting up. Please try again in a moment.</div>
        </div>`;
      container.scrollTop = container.scrollHeight;
    })
    .finally(() => {
      if (sendBtn) { sendBtn.disabled = false; sendBtn.innerHTML = '<i class="fas fa-paper-plane"></i>'; }
    });
}

function clearChat() {
  const container = document.getElementById('chatContainer');
  container.innerHTML = `
    <div class="chat-msg bot">
      <div style="width:30px;height:30px;border-radius:8px;background:var(--accent);display:flex;align-items:center;justify-content:center;font-size:13px;color:#fff;flex-shrink:0"><i class="fas fa-robot"></i></div>
      <div class="bubble">Chat cleared. Ask me anything about inventory, sales, or predictions!</div>
    </div>`;
}

function analyzeStockMovement() {
  const btn = event && event.target ? event.target : document.querySelector('[onclick*="analyzeStockMovement"]');
  if (btn) { btn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Analyzing...'; btn.disabled = true; }
  const baseUrl = typeof CTX !== 'undefined' ? CTX : '';
  fetch(baseUrl + '/ai?action=analyze-stock')
    .then(r => r.json())
    .then(data => {
      const resultDiv = document.getElementById('stockAnalysisResult');
      if (resultDiv) {
        resultDiv.innerHTML = `
          <h5 style="font-size:15px;font-weight:600;margin-bottom:16px"><i class="fas fa-check-circle text-success me-2"></i>Stock Analysis Complete</h5>
          <div class="row g-3">
            <div class="col-md-4 text-center">
              <div style="font-size:36px;font-weight:800;color:var(--success)">${data.fast_moving_count || 0}</div>
              <div style="font-size:12px;color:var(--text-muted);text-transform:uppercase;letter-spacing:0.5px">Fast Moving</div>
            </div>
            <div class="col-md-4 text-center">
              <div style="font-size:36px;font-weight:800;color:var(--warning)">${data.slow_moving_count || 0}</div>
              <div style="font-size:12px;color:var(--text-muted);text-transform:uppercase;letter-spacing:0.5px">Slow Moving</div>
            </div>
            <div class="col-md-4 text-center">
              <div style="font-size:36px;font-weight:800;color:var(--danger)">${data.dead_stock_count || 0}</div>
              <div style="font-size:12px;color:var(--text-muted);text-transform:uppercase;letter-spacing:0.5px">Dead Stock</div>
            </div>
          </div>
          ${data.recommendations ? `<div class="mt-3"><small style="color:var(--text-muted)">${data.recommendations.join('<br>')}</small></div>` : ''}
          <div class="text-center mt-3">
            <button class="btn btn-primary" onclick="analyzeStockMovement()"><i class="fas fa-sync-alt me-2"></i>Refresh Analysis</button>
          </div>`;
      }
      if (typeof App !== 'undefined' && App.showToast) {
        App.showToast('Stock analysis complete!', 'success');
      }
    })
    .catch(() => {
      if (typeof App !== 'undefined' && App.showToast) {
        App.showToast('Analysis failed. Please try again.', 'error');
      }
    })
    .finally(() => {
      if (btn) { btn.innerHTML = '<i class="fas fa-chart-pie me-2"></i>Analyze Stock'; btn.disabled = false; }
    });
}

function escapeHtml(text) {
  const div = document.createElement('div');
  div.textContent = text;
  return div.innerHTML;
}

function fetchAIPredictions() {
  const baseUrl = typeof CTX !== 'undefined' ? CTX : '';
  fetch(baseUrl + '/ai?action=analyze-stock')
    .then(r => r.json())
    .then(data => {
      const fast = document.querySelector('.stat-card .gradient-text');
      if (fast) fast.textContent = data.total_products || 0;
    })
    .catch(() => {});
}

document.addEventListener('DOMContentLoaded', function() {
  const aiChart = document.getElementById('aiTrendChart');
  if (aiChart && typeof Chart !== 'undefined') {
    const ctx = aiChart.getContext('2d');
    const isDark = document.documentElement.getAttribute('data-bs-theme') === 'dark';
    const gridColor = isDark ? 'rgba(255,255,255,0.03)' : 'rgba(0,0,0,0.03)';
    const textColor = isDark ? 'rgba(255,255,255,0.5)' : 'rgba(0,0,0,0.5)';
    new Chart(ctx, {
      type: 'line',
      data: {
        labels: ['Mon','Tue','Wed','Thu','Fri','Sat','Sun'],
        datasets: [{
          data: [3200, 2800, 4500, 3800, 5200, 6800, 5900],
          borderColor: '#6c5ce7',
          backgroundColor: function(c) {
            const g = c.chart.ctx.createLinearGradient(0,0,0,200);
            g.addColorStop(0, 'rgba(108,92,231,0.2)');
            g.addColorStop(1, 'rgba(108,92,231,0)');
            return g;
          },
          fill: true, tension: 0.4, pointRadius: 3, pointBackgroundColor: '#6c5ce7', borderWidth: 2
        }, {
          data: [2800, 3500, 3200, 4100, 3800, 4500, 4200],
          borderColor: 'rgba(0,206,201,0.5)',
          borderDash: [4, 4], borderWidth: 1.5, fill: false, tension: 0.4, pointRadius: 2
        }]
      },
      options: {
        responsive: true, maintainAspectRatio: false,
        plugins: { legend: { display: false } },
        scales: {
          x: { grid: { color: gridColor, drawBorder: false }, ticks: { color: textColor, font: { size: 10 } } },
          y: { grid: { color: gridColor, drawBorder: false }, ticks: { color: textColor, font: { size: 10 } }, beginAtZero: true }
        }
      }
    });
  }
  const chatInput = document.getElementById('chatInput');
  if (chatInput) chatInput.focus();
});
