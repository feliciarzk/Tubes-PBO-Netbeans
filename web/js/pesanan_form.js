
        const pickup = document.getElementById('pickup-fields');
        const addressOther = document.getElementById('address-other');

        function sync() {
            
            const alamat = document.querySelector('[name=alamatMode]:checked')?.value;
            
            addressOther.hidden = alamat !== 'lain';
        }

        document.querySelectorAll('[name=alamatMode]')
            .forEach(el => el.addEventListener('change', sync));
        sync();

        const BULAN = ['Januari', 'Februari', 'Maret', 'April', 'Mei', 'Juni', 'Juli', 'Agustus', 'September', 'Oktober', 'November', 'Desember'];
        const HARI = ['Sen', 'Sel', 'Rab', 'Kam', 'Jum', 'Sab', 'Min'];
        const pad = n => String(n).padStart(2, '0');
        const iso = d => `${d.getFullYear()}-${pad(d.getMonth() + 1)}-${pad(d.getDate())}`;
        const parseISO = v => { const [y, m, d] = v.split('-').map(Number); return new Date(y, m - 1, d); };
        const labelTanggal = d => `${d.getDate()} ${BULAN[d.getMonth()].slice(0, 3)} ${d.getFullYear()}`;

        function closeAll() {
            document.querySelectorAll('.dd.open').forEach(dd => {
                dd.classList.remove('open');
                dd.querySelector('.dd-panel').hidden = true;
                dd.querySelector('.dd-trigger').setAttribute('aria-expanded', 'false');
            });
        }

        document.addEventListener('click', closeAll);
        document.addEventListener('keydown', e => { if (e.key === 'Escape') closeAll(); });

        document.querySelectorAll('.dd').forEach(dd => {
            const trigger = dd.querySelector('.dd-trigger');
            const panel = dd.querySelector('.dd-panel');
            const valueEl = dd.querySelector('.dd-value');
            const hidden = dd.querySelector('input[type=hidden]');
            const error = dd.parentElement.querySelector('.field-error');

            const setText = text => {
                valueEl.textContent = text || valueEl.dataset.placeholder;
                valueEl.classList.toggle('placeholder', !text);
            };
            const setValue = (value, text) => {
                hidden.value = value;
                setText(text);
                dd.classList.remove('invalid');
                error.hidden = true;
            };
            const open = () => {
                closeAll();
                if (dd.dataset.dd === 'date') renderCal();
                dd.classList.add('open');
                panel.hidden = false;
                trigger.setAttribute('aria-expanded', 'true');
            };

            // klik di dalam dropdown tidak dianggap klik di luar
            dd.addEventListener('click', e => e.stopPropagation());
            trigger.addEventListener('click', () => dd.classList.contains('open') ? closeAll() : open());

            // ----- jam -----
            if (dd.dataset.dd === 'time') {
                const items = [...panel.querySelectorAll('li')];
                const pilih = li => {
                    items.forEach(i => i.removeAttribute('aria-selected'));
                    li.setAttribute('aria-selected', 'true');
                    setValue(li.dataset.value, li.textContent.trim());
                    closeAll();
                    trigger.focus();
                };
                const awal = items.find(i => i.dataset.value === hidden.value);
                if (awal) awal.setAttribute('aria-selected', 'true');
                setText(awal ? awal.textContent.trim() : '');

                items.forEach(li => li.addEventListener('click', () => pilih(li)));
                trigger.addEventListener('keydown', e => {
                    if (e.key === 'ArrowDown') {
                        e.preventDefault();
                        open();
                        (items.find(i => i.getAttribute('aria-selected')) || items[0]).focus();
                    }
                });
                panel.addEventListener('keydown', e => {
                    const i = items.indexOf(document.activeElement);
                    if (e.key === 'ArrowDown') { e.preventDefault(); items[Math.min(i + 1, items.length - 1)].focus(); }
                    if (e.key === 'ArrowUp') { e.preventDefault(); items[Math.max(i - 1, 0)].focus(); }
                    if (e.key === 'Enter' || e.key === ' ') { e.preventDefault(); if (i >= 0) pilih(items[i]); }
                });
            }

            // ----- tanggal -----
            let renderCal = () => {};
            if (dd.dataset.dd === 'date') {
                const min = parseISO(dd.dataset.min);
                let view = hidden.value ? parseISO(hidden.value) : new Date(min);
                view = new Date(view.getFullYear(), view.getMonth(), 1);
                setText(hidden.value ? labelTanggal(parseISO(hidden.value)) : '');

                renderCal = () => {
                    const sel = hidden.value ? iso(parseISO(hidden.value)) : null;
                    const offset = (view.getDay() + 6) % 7; // minggu mulai hari Senin
                    const total = new Date(view.getFullYear(), view.getMonth() + 1, 0).getDate();
                    const bulanMin = new Date(min.getFullYear(), min.getMonth(), 1);

                    let html = `<div class="cal-head">
                        <button type="button" class="cal-nav" data-nav="-1" aria-label="Bulan sebelumnya" ${view <= bulanMin ? 'disabled' : ''}>&lsaquo;</button>
                        <strong>${BULAN[view.getMonth()]} ${view.getFullYear()}</strong>
                        <button type="button" class="cal-nav" data-nav="1" aria-label="Bulan berikutnya">&rsaquo;</button>
                    </div><div class="cal-grid">`;
                    HARI.forEach(h => html += `<span class="cal-wd">${h}</span>`);
                    for (let i = 0; i < offset; i++) html += '<span></span>';
                    for (let n = 1; n <= total; n++) {
                        const d = new Date(view.getFullYear(), view.getMonth(), n);
                        const kelas = ['cal-day', iso(d) === iso(min) ? 'today' : '', iso(d) === sel ? 'selected' : ''].join(' ');
                        html += `<button type="button" class="${kelas}" data-date="${iso(d)}" ${d < min ? 'disabled' : ''}>${n}</button>`;
                    }
                    html += `</div><div class="cal-foot">
                        <button type="button" class="btn btn-ghost btn-sm" data-act="clear">Hapus</button>
                        <button type="button" class="btn btn-primary btn-sm" data-act="today">Hari ini</button>
                    </div>`;
                    panel.innerHTML = html;
                };

                panel.addEventListener('click', e => {
                    const nav = e.target.closest('[data-nav]');
                    const day = e.target.closest('[data-date]');
                    const act = e.target.closest('[data-act]');

                    if (nav) {
                        view = new Date(view.getFullYear(), view.getMonth() + Number(nav.dataset.nav), 1);
                        renderCal();
                    } else if (day) {
                        setValue(day.dataset.date, labelTanggal(parseISO(day.dataset.date)));
                        closeAll();
                    } else if (act && act.dataset.act === 'today') {
                        setValue(iso(min), labelTanggal(min));
                        closeAll();
                    } else if (act && act.dataset.act === 'clear') {
                        hidden.value = '';
                        setText('');
                        closeAll();
                    }
                });
            }
        });

        document.querySelector('.order-form').addEventListener('submit', e => {
            if (pickup.hidden) return;
            const kosong = [...pickup.querySelectorAll('.dd')].filter(dd => !dd.querySelector('input[type=hidden]').value);
            if (!kosong.length) return;
            e.preventDefault();
            kosong.forEach(dd => {
                dd.classList.add('invalid');
                dd.parentElement.querySelector('.field-error').hidden = false;
            });
            kosong[0].querySelector('.dd-trigger').focus();
        });
    