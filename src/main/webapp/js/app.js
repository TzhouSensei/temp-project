/** Đếm ngược thời gian thanh toán trên hóa đơn — tự reload khi hết hạn. */
(() => {
    const timer = document.getElementById('timer');
    if (!timer || !timer.dataset.deadline) return;

    const end = new Date(timer.dataset.deadline).getTime();
    const tick = () => {
        const remain = Math.max(0, end - Date.now());
        const m = Math.floor(remain / 60000);
        const s = Math.floor(remain / 1000) % 60;
        timer.textContent = String(m).padStart(2, '0') + ':' + String(s).padStart(2, '0');
        if (remain === 0) location.reload();
    };
    tick();
    setInterval(tick, 1000);
})();
