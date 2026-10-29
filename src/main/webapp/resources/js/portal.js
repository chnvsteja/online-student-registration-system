/* Student Registration Portal - client-side behaviour (no dependencies beyond Bootstrap 5).
   Client-side checks are a convenience only; the server validates and authorises everything again. */
(function () {
    'use strict';

    /* ---- 1. Form validation + loading indicator ---- */
    document.querySelectorAll('form.needs-validation').forEach(function (form) {
        form.addEventListener('submit', function (event) {
            var pw = form.querySelector('[data-match-source]');
            var cf = form.querySelector('[data-match-target]');
            if (pw && cf) {
                cf.setCustomValidity(pw.value !== cf.value ? 'Passwords do not match' : '');
            }
            if (!form.checkValidity()) {
                event.preventDefault();
                event.stopPropagation();
                var firstInvalid = form.querySelector(':invalid');
                if (firstInvalid) { firstInvalid.focus(); }
            } else if (!form.hasAttribute('data-confirm')) {
                showLoading(form);
            }
            form.classList.add('was-validated');
        }, false);
    });

    function showLoading(form) {
        var btn = form.querySelector('button[type="submit"][data-loading-text]');
        if (!btn) { return; }
        setTimeout(function () {
            btn.disabled = true;
            btn.innerHTML = '<span class="spinner-border" role="status" aria-hidden="true"></span>' + btn.getAttribute('data-loading-text');
        }, 0);
    }

    /* ---- 2. Confirmation dialog for forms marked with data-confirm="message" ---- */
    var modalEl = document.getElementById('confirmModal');
    var pendingForm = null;
    if (modalEl && window.bootstrap) {
        var modal = new bootstrap.Modal(modalEl);
        document.addEventListener('submit', function (event) {
            var form = event.target;
            if (!form.hasAttribute || !form.hasAttribute('data-confirm') || form.dataset.confirmed === 'true') { return; }
            if (event.defaultPrevented) { return; }            // failed validation
            event.preventDefault();
            pendingForm = form;
            document.getElementById('confirmModalBody').textContent = form.getAttribute('data-confirm');
            var okBtn = document.getElementById('confirmModalOk');
            okBtn.className = 'btn ' + (form.getAttribute('data-confirm-class') || 'btn-primary');
            okBtn.textContent = form.getAttribute('data-confirm-label') || 'Confirm';
            modal.show();
        });
        document.getElementById('confirmModalOk').addEventListener('click', function () {
            if (pendingForm) {
                pendingForm.dataset.confirmed = 'true';
                modal.hide();
                pendingForm.submit();
            }
        });
    }

    /* ---- 3. Searchable, client-paginated tables:  <table class="js-table" data-page-size="10"> ---- */
    document.querySelectorAll('table.js-table').forEach(function (table, idx) {
        var pageSize = parseInt(table.getAttribute('data-page-size') || '10', 10);
        var tbody = table.tBodies[0];
        if (!tbody) { return; }
        var rows = Array.prototype.slice.call(tbody.rows);
        var wrapper = table.closest('.table-responsive') || table;
        var tools = document.createElement('div');
        tools.className = 'table-tools';
        var searchId = 'tableSearch' + idx;
        tools.innerHTML = '<label class="visually-hidden" for="' + searchId + '">Search table</label>' +
            '<input type="search" id="' + searchId + '" class="form-control form-control-sm" placeholder="Search this table...">' +
            '<span class="small text-muted js-count"></span>';
        wrapper.parentNode.insertBefore(tools, wrapper);
        var pager = document.createElement('nav');
        pager.className = 'py-3';
        wrapper.parentNode.insertBefore(pager, wrapper.nextSibling);
        var input = tools.querySelector('input');
        var count = tools.querySelector('.js-count');
        var page = 1;

        function render() {
            var term = input.value.trim().toLowerCase();
            var matches = rows.filter(function (r) { return term === '' || r.textContent.toLowerCase().indexOf(term) > -1; });
            var pages = Math.max(1, Math.ceil(matches.length / pageSize));
            if (page > pages) { page = pages; }
            rows.forEach(function (r) { r.style.display = 'none'; });
            matches.slice((page - 1) * pageSize, page * pageSize).forEach(function (r) { r.style.display = ''; });
            count.textContent = matches.length + ' record' + (matches.length === 1 ? '' : 's');
            var html = '';
            if (pages > 1) {
                html = '<ul class="pagination pagination-sm justify-content-center mb-0">';
                for (var p = 1; p <= pages; p++) {
                    html += '<li class="page-item' + (p === page ? ' active' : '') + '"><a href="#" class="page-link" data-p="' + p + '">' + p + '</a></li>';
                }
                html += '</ul>';
            }
            pager.innerHTML = html;
        }
        input.addEventListener('input', function () { page = 1; render(); });
        pager.addEventListener('click', function (e) {
            var a = e.target.closest('a[data-p]');
            if (a) { e.preventDefault(); page = parseInt(a.getAttribute('data-p'), 10); render(); }
        });
        render();
    });

    /* ---- 4. Auto-dismiss success alerts after 8 seconds ---- */
    setTimeout(function () {
        document.querySelectorAll('.alert-success.alert-dismissible').forEach(function (el) {
            if (window.bootstrap) { bootstrap.Alert.getOrCreateInstance(el).close(); }
        });
    }, 8000);

    /* ---- 5. Show / hide password buttons ---- */
    document.querySelectorAll('[data-toggle-password]').forEach(function (btn) {
        btn.addEventListener('click', function () {
            var input = document.getElementById(btn.getAttribute('data-toggle-password'));
            if (!input) { return; }
            var show = input.type === 'password';
            input.type = show ? 'text' : 'password';
            btn.setAttribute('aria-pressed', show ? 'true' : 'false');
            btn.querySelector('i').className = show ? 'fa-solid fa-eye-slash' : 'fa-solid fa-eye';
        });
    });
})();
