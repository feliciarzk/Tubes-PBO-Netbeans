<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page import="java.util.List, java.util.Map, swash.config.SwashConfig, swash.pesanan.Order" %>
<%!
    private String esc(String s) {
        if (s == null) return "";
        return s.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;").replace("\"", "&quot;");
    }
%>
<%
    String ctx = request.getContextPath();
    List<Order> unpaid = (List<Order>) request.getAttribute("unpaid");
    List<Order> paid = (List<Order>) request.getAttribute("paid");
    String flashSuccess = (String) session.getAttribute("flashSuccess");
    String flashError = (String) session.getAttribute("flashError");
    if (flashSuccess != null) session.removeAttribute("flashSuccess");
    if (flashError != null) session.removeAttribute("flashError");
%>
<!DOCTYPE html>
<html lang="id">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Pembayaran | SWASH</title>
    <link rel="preconnect" href="https://fonts.googleapis.com">
    <link href="https://fonts.googleapis.com/css2?family=DM+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
    <link rel="stylesheet" href="<%= ctx %>/css/admin.css">
    <link rel="stylesheet" href="<%= ctx %>/css/customer.css">
</head>
<body>
<div class="admin-layout">
    <%@ include file="_nav.jspf" %>

    <main class="admin-main">
        <header class="admin-topbar">
            <h1>Pembayaran</h1>
        </header>

        <% if (flashSuccess != null) { %>
            <div class="od-flash show"><%= esc(flashSuccess) %></div>
        <% } %>
        <% if (flashError != null) { %>
            <div class="od-flash show"><%= esc(flashError) %></div>
        <% } %>

        <section class="panel">
            <div class="panel-heading"><h3>Menunggu dibayar</h3></div>

            <% if (unpaid == null || unpaid.isEmpty()) { %>
                <p>Tidak ada tagihan.</p>
            <% } else { %>
                <% for (Order order : unpaid) {
                       String totalRp = order.getPrice() != null ? SwashConfig.formatRupiah(order.getPrice()) : "-";
                %>
                    <% if ("review".equals(order.getPaymentStatus())) { %>
                        <div class="bill-row">
                            <div class="bill-info">
                                <strong><%= esc(order.getCode()) %></strong> &middot; <%= esc(order.getServiceName()) %>
                                <small><%= order.getWeight() != null ? order.getWeight() : 0 %> kg &middot; bukti sudah dikirim</small>
                            </div>
                            <strong><%= totalRp %></strong>
                            <span class="order-status status-payment">Menunggu verifikasi admin</span>
                        </div>
                    <% } else { %>
                        <form method="POST" action="<%= ctx %>/customer/pembayaran/bayar" class="bill-row"
                              data-action="<%= ctx %>/customer/pembayaran/bayar?order_id=<%= order.getId() %>"
                              data-order-id="<%= order.getId() %>"
                              data-code="<%= esc(order.getCode()) %>" data-service="<%= esc(order.getServiceName()) %>" data-total="<%= totalRp %>">
                            <div class="bill-info">
                                <strong><%= esc(order.getCode()) %></strong> &middot; <%= esc(order.getServiceName()) %>
                                <small><%= order.getWeight() != null ? order.getWeight() : 0 %> kg</small>
                            </div>
                            <strong><%= totalRp %></strong>

                            <div class="dd" data-dropdown>
                                <input type="hidden" name="payment_method" value="">
                                <button type="button" class="dd-trigger" aria-haspopup="listbox" aria-expanded="false" aria-label="Metode pembayaran">
                                    <span class="dd-label is-placeholder">Pilih metode</span>
                                    <svg class="dd-chevron" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.2" stroke-linecap="round" stroke-linejoin="round"><path d="m6 9 6 6 6-6"/></svg>
                                </button>
                                <ul class="dd-menu" role="listbox" hidden>
                                    <% for (Map.Entry<String, String> m : SwashConfig.PAYMENT_METHODS.entrySet()) {
                                           if ("tunai".equals(m.getKey())) continue;
                                    %>
                                        <li class="dd-item" role="option" tabindex="-1" data-value="<%= m.getKey() %>" aria-selected="false"><%= m.getValue() %></li>
                                    <% } %>
                                </ul>
                            </div>

                            <button type="submit" class="btn btn-primary btn-sm"><%= "rejected".equals(order.getPaymentStatus()) ? "Kirim ulang" : "Bayar" %></button>
                        </form>
                        <% if ("rejected".equals(order.getPaymentStatus())) { %>
                            <small class="pay-error">Pembayaran ditolak: <%= esc(order.getPaymentRejectReason()) %>. Silakan kirim ulang bukti.</small>
                        <% } %>
                    <% } %>
                <% } %>
            <% } %>
        </section>

        <section class="panel">
            <div class="panel-heading"><h3>Riwayat pembayaran</h3></div>

            <% if (paid == null || paid.isEmpty()) { %>
                <p>Belum ada pembayaran.</p>
            <% } else { %>
                <% for (Order order : paid) { %>
                    <div class="bill-row">
                        <div class="bill-info">
                            <strong><%= esc(order.getCode()) %></strong> &middot; <%= esc(order.getServiceName()) %>
                            <small><%= esc(order.getPaidAt() != null ? order.getPaidAt() : "-") %> &middot; <%= esc(order.getPaymentMethodLabel()) %></small>
                        </div>
                        <strong><%= order.getPrice() != null ? SwashConfig.formatRupiah(order.getPrice()) : "-" %></strong>
                    </div>
                <% } %>
            <% } %>
        </section>

        <div class="pay-modal" id="pay-modal" role="dialog" aria-modal="true" aria-labelledby="pay-title" hidden>
            <div class="pay-backdrop" data-close></div>

            <form method="POST" enctype="multipart/form-data" class="pay-card" id="pay-form" tabindex="-1">
                <input type="hidden" name="order_id" id="pay-order-id">
                <input type="hidden" name="payment_method" id="pay-method">

                <div class="pay-head">
                    <div>
                        <h3 id="pay-title">Konfirmasi pembayaran</h3>
                        <small id="pay-order"></small>
                    </div>
                    <button type="button" class="pay-x" data-close aria-label="Tutup">&times;</button>
                </div>

                <div class="pay-total"><span>Total</span><strong id="pay-total"></strong></div>

                <div class="transfer-box" id="pay-transfer">
                    <div>
                        <span><%= SwashConfig.BANK_NAME %></span>
                        <strong><%= SwashConfig.BANK_NUMBER %></strong>
                        <small>a.n. <%= SwashConfig.BANK_HOLDER %></small>
                    </div>
                    <button type="button" class="btn btn-ghost btn-sm" data-copy="<%= SwashConfig.BANK_NUMBER %>">Salin</button>
                </div>

                <div class="qris-box" id="pay-qris" hidden>
                    <div class="qris-img">QRIS</div>
                    <small>Scan dengan aplikasi e-wallet atau m-banking.</small>
                </div>

                <div class="pay-field" id="pay-sender">
                    <label for="sender_name">Nama pengirim</label>
                    <input id="sender_name" name="sender_name" placeholder="Sesuai nama di rekening">
                </div>

                <div class="pay-field">
                    <label for="proof">Bukti pembayaran</label>
                    <label class="upload" for="proof">
                        <input id="proof" type="file" name="proof" accept="image/*,.pdf" required>
                        <img id="proof-preview" alt="Pratinjau bukti" hidden>
                        <span id="proof-text">Pilih file atau seret ke sini</span>
                        <small>JPG, PNG, atau PDF. Maksimal 2 MB.</small>
                    </label>
                    <small class="pay-error" id="proof-error" hidden></small>
                </div>

                <div class="pay-field">
                    <label for="pay_note">Catatan (opsional)</label>
                    <input id="pay_note" name="note">
                </div>

                <div class="pay-actions">
                    <button type="button" class="btn btn-ghost" data-close>Batal</button>
                    <button type="submit" class="btn btn-primary">Kirim bukti</button>
                </div>
            </form>
        </div>

        <footer class="admin-footer"><span>SWASH Laundry Service</span><span>Dashboard Pelanggan</span></footer>
    </main>
</div>

<script>
    (function () {
        var modal = document.getElementById('pay-modal');
        var payForm = document.getElementById('pay-form');
        var proof = document.getElementById('proof');
        var proofText = document.getElementById('proof-text');
        var proofPreview = document.getElementById('proof-preview');
        var proofError = document.getElementById('proof-error');
        var MAX_SIZE = 2 * 1024 * 1024;

        function resetProof() {
            proofText.textContent = 'Pilih file atau seret ke sini';
            proofPreview.hidden = true;
            proofPreview.removeAttribute('src');
            proofError.hidden = true;
        }

        function openModal(row, method) {
            var isTransfer = method === 'transfer';
            payForm.action = row.dataset.action;
            document.getElementById('pay-order-id').value = row.dataset.orderId;
            document.getElementById('pay-order').textContent = row.dataset.code + ' \u00b7 ' + row.dataset.service;
            document.getElementById('pay-total').textContent = row.dataset.total;
            document.getElementById('pay-method').value = method;
            document.getElementById('pay-transfer').hidden = !isTransfer;
            document.getElementById('pay-sender').hidden = !isTransfer;
            document.getElementById('pay-qris').hidden = isTransfer;
            modal.hidden = false;
            document.body.classList.add('modal-open');
            payForm.focus();
        }

        function closeModal() {
            modal.hidden = true;
            document.body.classList.remove('modal-open');
            payForm.reset();
            resetProof();
        }

        modal.querySelectorAll('[data-close]').forEach(function (el) {
            el.addEventListener('click', closeModal);
        });

        proof.addEventListener('change', function () {
            var file = proof.files[0];
            proofError.hidden = true;
            if (!file) { resetProof(); return; }
            if (file.size > MAX_SIZE) {
                proof.value = '';
                resetProof();
                proofError.textContent = 'Ukuran file maksimal 2 MB.';
                proofError.hidden = false;
                return;
            }
            proofText.textContent = file.name;
            if (file.type.indexOf('image/') === 0) {
                proofPreview.src = URL.createObjectURL(file);
                proofPreview.hidden = false;
            } else {
                proofPreview.hidden = true;
            }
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
</script>
</body>
</html>
