/* ============================================================
   ΑΧΙΛΛΕΑΣ · ΔΗΜΟΣ ΦΑΡΣΑΛΩΝ 2026 — PLACEHOLDERS ΕΙΚΟΝΩΝ
   Κάθε <img> μέσα σε .media-fallback που δεν φορτώνει κρύβεται
   και η θέση γεμίζει με gradient + το data-label της.
   Έτσι οι σελίδες δουλεύουν πλήρως και πριν μπουν τα JPG.
   ============================================================ */
(function () {
    'use strict';

    function markMissing(img) {
        var host = img.closest('.media-fallback');
        if (host) {
            host.classList.add('is-missing');
        }
        img.setAttribute('aria-hidden', 'true');
    }

    function watch(img) {
        if (!img || img.dataset.mediaWatched === '1') return;
        img.dataset.mediaWatched = '1';

        img.addEventListener('error', function () {
            markMissing(img);
        });

        // Εικόνα από cache που απέτυχε πριν προλάβουμε να συνδεθούμε.
        if (img.complete && img.naturalWidth === 0) {
            markMissing(img);
        }
    }

    function init(root) {
        var scope = root || document;
        var images = scope.querySelectorAll('.media-fallback img');
        Array.prototype.forEach.call(images, watch);
    }

    window.AchillesMedia = {
        init: init,
        watch: watch,
        markMissing: markMissing
    };

    if (document.readyState === 'loading') {
        document.addEventListener('DOMContentLoaded', function () {
            init();
        });
    } else {
        init();
    }
})();
