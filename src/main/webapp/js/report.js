function generateReport() {
  const btn = document.getElementById('reportBtn');
  if (btn) {
    btn.disabled = true;
    btn.innerHTML = '<span class="spinner-border spinner-border-sm me-2"></span>Generating...';
  }
  const baseUrl = typeof CTX !== 'undefined' ? CTX : '';
  fetch(baseUrl + '/ai?action=report')
    .then(r => {
      if (!r.ok) throw new Error('Report generation failed');
      return r.blob();
    })
    .then(blob => {
      const url = window.URL.createObjectURL(blob);
      const a = document.createElement('a');
      a.href = url;
      const now = new Date();
      const ts = now.getFullYear() + String(now.getMonth()+1).padStart(2,'0') + String(now.getDate()).padStart(2,'0')
               + '_' + String(now.getHours()).padStart(2,'0') + String(now.getMinutes()).padStart(2,'0');
      a.download = 'inventory_report_' + ts + '.pdf';
      document.body.appendChild(a);
      a.click();
      document.body.removeChild(a);
      window.URL.revokeObjectURL(url);
      if (btn) {
        btn.disabled = false;
        btn.innerHTML = '<i class="fas fa-file-pdf me-2"></i>Generate Report';
      }
      if (typeof App !== 'undefined' && App.showToast) {
        App.showToast('PDF report downloaded successfully!', 'success');
      }
    })
    .catch(err => {
      if (btn) {
        btn.disabled = false;
        btn.innerHTML = '<i class="fas fa-file-pdf me-2"></i>Generate Report';
      }
      if (typeof App !== 'undefined' && App.showToast) {
        App.showToast('Report generation failed. Ensure the AI backend is running.', 'error');
      }
    });
}
