
        (function () {
            var modal = document.getElementById('pay-modal');
            var payForm = document.getElementById('pay-form');
            function openModal(row, method) {
                var isTransfer = method === 'transfer';
                document.getElementById('pay-kode').value = row.dataset.code;
                document.getElementById('pay-order').textContent = row.dataset.code + ' · ' + row.dataset.service;
                document.getElementById('pay-total').textContent = row.dataset.total;
                document.getElementById('pay-method').value = method;
                document.getElementById('pay-transfer').hidden = !isTransfer;
                document.getElementById('pay-sender').hidden = !isTransfer;
                modal.querySelectorAll('#pay-sender input').forEach(function (i) { i.required = isTransfer; });
                document.getElementById('pay-qris').hidden = isTransfer;
                modal.hidden = false;
                document.body.classList.add('modal-open');
                payForm.focus();
            }

            function closeModal() {
                modal.hidden = true;
                document.body.classList.remove('modal-open');
                payForm.reset();
                
            }

            modal.querySelectorAll('[data-close]').forEach(function (el) {
                el.addEventListener('click', closeModal);
            });

            var dropdowns = document.querySelectorAll('[data-dropdown]');

            function closeAll() {
                dropdowns.forEach(function (dd) {
                    dd.querySelector('.dd-menu').hidden = true;
                    dd.querySelector('.dd-trigger').setAttribute('aria-expanded', 'false');
                });
            }

            dropdowns.forEach(function (dd) {
                var trigger = dd.querySelector('.dd-trigger');
                var menu = dd.querySelector('.dd-menu');
                var input = dd.querySelector('input[type="hidden"]');
                var label = dd.querySelector('.dd-label');
                var items = Array.prototype.slice.call(menu.querySelectorAll('.dd-item'));

                function open() {
                    closeAll();
                    menu.hidden = false;
                    trigger.setAttribute('aria-expanded', 'true');
                }

                function close() {
                    menu.hidden = true;
                    trigger.setAttribute('aria-expanded', 'false');
                }

                function choose(item) {
                    items.forEach(function (i) { i.setAttribute('aria-selected', 'false'); });
                    item.setAttribute('aria-selected', 'true');
                    input.value = item.dataset.value;
                    label.textContent = item.textContent;
                    label.classList.remove('is-placeholder');
                    trigger.classList.remove('dd-error');
                    close();
                    trigger.focus();
                }

                function focusItem(index) {
                    var next = items[(index + items.length) % items.length];
                    if (next) next.focus();
                }

                trigger.addEventListener('click', function (e) {
                    e.stopPropagation();
                    menu.hidden ? open() : close();
                });

                trigger.addEventListener('keydown', function (e) {
                    if (e.key === 'ArrowDown' || e.key === 'ArrowUp') {
                        e.preventDefault();
                        open();
                        focusItem(e.key === 'ArrowDown' ? 0 : items.length - 1);
                    }
                });

                items.forEach(function (item, index) {
                    item.addEventListener('click', function () { choose(item); });
                    item.addEventListener('keydown', function (e) {
                        if (e.key === 'ArrowDown') { e.preventDefault(); focusItem(index + 1); }
                        else if (e.key === 'ArrowUp') { e.preventDefault(); focusItem(index - 1); }
                        else if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); choose(item); }
                        else if (e.key === 'Escape') { close(); trigger.focus(); }
                        else if (e.key === 'Tab') { close(); }
                    });
                });

                dd.closest('form').addEventListener('submit', function (e) {
                    e.preventDefault();
                    if (!input.value) {
                        trigger.classList.add('dd-error');
                        open();
                        return;
                    }
                    openModal(this, input.value);
                });
            });

            document.querySelectorAll('[data-copy]').forEach(function (btn) {
                btn.addEventListener('click', function () {
                    navigator.clipboard.writeText(btn.dataset.copy).then(function () {
                        btn.textContent = 'Tersalin';
                        setTimeout(function () { btn.textContent = 'Salin'; }, 1500);
                    }).catch(function () {
                        btn.textContent = 'Gagal menyalin';
                        setTimeout(function () { btn.textContent = 'Salin'; }, 1500);
                    });
                });
            });

            document.addEventListener('click', closeAll);
            document.addEventListener('keydown', function (e) {
                if (e.key !== 'Escape') return;
                closeAll();
                if (!modal.hidden) closeModal();
            });
        })();
    