/* ============================================================
   ΑΧΙΛΛΕΑΣ · ΔΗΜΟΣ ΦΑΡΣΑΛΩΝ 2026 — ΑΡΧΙΚΗ ΣΕΛΙΔΑ
   Μικρές βελτιώσεις εισόδου. Λειτουργεί και χωρίς JavaScript.
   ============================================================ */
(function () {
    'use strict';

    document.addEventListener('DOMContentLoaded', function () {
        document.body.classList.add('is-ready');

        var cards = Array.prototype.slice.call(document.querySelectorAll('.experience-card'));

        // Κινητό: μια ελαφριά ανάδραση αφής χωρίς να ανοίγει πρόωρα τον σύνδεσμο.
        cards.forEach(function (card) {
            card.addEventListener('pointerdown', function () {
                card.classList.add('is-pressed');
            }, { passive: true });

            ['pointerup', 'pointercancel', 'pointerleave'].forEach(function (eventName) {
                card.addEventListener(eventName, function () {
                    card.classList.remove('is-pressed');
                }, { passive: true });
            });
        });

        // Συντόμευση 1 / 2 / 3 για γρήγορη επιλογή σε kiosk ή πληκτρολόγιο.
        document.addEventListener('keydown', function (event) {
            if (event.altKey || event.ctrlKey || event.metaKey) return;
            var tag = document.activeElement && document.activeElement.tagName;
            if (tag === 'INPUT' || tag === 'TEXTAREA') return;

            var index = { '1': 0, '2': 1, '3': 2 }[event.key];
            if (typeof index !== 'number' || !cards[index]) return;

            event.preventDefault();
            window.location.href = cards[index].getAttribute('href');
        });
    });
})();
