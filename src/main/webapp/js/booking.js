/**
 * Bảng đặt lịch — click ô trắng → form → hóa đơn ảo
 */
document.addEventListener('DOMContentLoaded', () => {
    const ctx = window.BOOKING_CTX || '';
    const table = document.getElementById('schedule-table');
    const dateInput = document.getElementById('booking-date');
    const modalEl = document.getElementById('bookingModal');
    const formEl = document.getElementById('booking-form');
    const modalError = document.getElementById('modal-error');
    const btnConfirm = document.getElementById('btn-confirm');
    const btnNext = document.getElementById('btn-next');
    const progressBar = document.getElementById('footer-progress-bar');

    if (!table) return;

    const modal = modalEl && typeof bootstrap !== 'undefined' ? new bootstrap.Modal(modalEl) : null;
    const currentDate = window.BOOKING_DATE || dateInput?.value;
    let selectedTd = null;

    if (dateInput) {
        dateInput.addEventListener('change', () => {
            if (dateInput.value) window.location.href = `${ctx}/booking?date=${dateInput.value}`;
        });
    }

    table.addEventListener('click', (e) => {
        const td = e.target.closest('td.slot-td.free');
        if (!td) return;
        selectSlot(td);
        openModal(td);
    });

    btnNext?.addEventListener('click', () => {
        if (selectedTd) openModal(selectedTd);
    });

    function selectSlot(td) {
        if (selectedTd) selectedTd.classList.remove('selected');
        selectedTd = td;
        td.classList.add('selected');
        btnNext.disabled = false;
        if (progressBar) progressBar.style.width = '55%';
    }

    function formatDateVi(iso) {
        const [y, m, d] = (iso || '').split('-');
        return d ? `${d}/${m}/${y}` : '';
    }

    function formatTime(t) {
        return (t || '').replace('-', ' - ');
    }

    function openModal(td) {
        if (!modal) return;
        document.getElementById('form-field').value = td.dataset.field;
        document.getElementById('form-slot').value = td.dataset.slot;
        document.getElementById('form-date').value = currentDate;
        document.getElementById('modal-field').textContent = td.dataset.fieldName;
        document.getElementById('modal-date').textContent = formatDateVi(currentDate);
        document.getElementById('modal-time').textContent = formatTime(td.dataset.time);
        document.getElementById('form-name').value = '';
        document.getElementById('form-phone').value = '';
        document.getElementById('form-note').value = '';
        modalError.classList.add('d-none');
        modal.show();
        setTimeout(() => document.getElementById('form-name')?.focus(), 300);
    }

    formEl?.addEventListener('submit', async (e) => {
        e.preventDefault();
        modalError.classList.add('d-none');

        const name = document.getElementById('form-name').value.trim();
        const phone = document.getElementById('form-phone').value.trim();

        if (!name) {
            modalError.textContent = 'Họ và tên không được để trống.';
            modalError.classList.remove('d-none');
            return;
        }
        if (!/^(0|\+84)[0-9]{9}$/.test(phone)) {
            modalError.textContent = 'Số điện thoại không đúng (VD: 0912345678).';
            modalError.classList.remove('d-none');
            return;
        }

        btnConfirm.disabled = true;
        const old = btnConfirm.textContent;
        btnConfirm.textContent = 'Đang xử lý...';

        try {
            const body = new URLSearchParams(new FormData(formEl));
            const res = await fetch(`${ctx}/api/schedule`, {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded;charset=UTF-8' },
                body
            });
            const json = await res.json();
            if (!json.ok) throw new Error(json.message || 'Đặt sân thất bại');
            if (progressBar) progressBar.style.width = '100%';
            window.location.href = json.data.redirectUrl;
        } catch (err) {
            modalError.textContent = err.message;
            modalError.classList.remove('d-none');
        } finally {
            btnConfirm.disabled = false;
            btnConfirm.textContent = old;
        }
    });
});
