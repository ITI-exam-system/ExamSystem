// Exam page: countdown timer, progress counters, question navigator and the
// confirmation dialog for unanswered questions.
// NOTE: the timer is client-side only. The database does not store a start time,
// so the server cannot enforce the duration. The end time is remembered in the
// browser so a refresh does not restart the clock.
(function () {
    'use strict';

    var form = document.getElementById('examForm');
    var timerElement = document.getElementById('timer');
    var submitButton = document.getElementById('submitBtn');
    var overlay = document.getElementById('confirmOverlay');
    var confirmText = document.getElementById('confirmText');
    var backButton = document.getElementById('confirmBack');
    var submitAnywayButton = document.getElementById('confirmSubmit');
    var answeredElement = document.getElementById('answeredCount');
    var remainingElement = document.getElementById('remainingCount');
    var progressBar = document.getElementById('progressBar');
    var chips = document.querySelectorAll('.chips .chip');

    if (!form || !timerElement) {
        return;
    }

    var submitted = false;
    var storageKey = timerElement.getAttribute('data-key');

    function pad(value) {
        return value < 10 ? '0' + value : String(value);
    }

    function questions() {
        return form.querySelectorAll('fieldset.question');
    }

    function isAnswered(fieldset) {
        return fieldset.querySelector('input[type="radio"]:checked') !== null;
    }

    function unansweredQuestions() {
        return Array.prototype.filter.call(questions(), function (q) { return !isAnswered(q); });
    }

    function clearStoredTimer() {
        try {
            if (storageKey) {
                window.localStorage.removeItem(storageKey);
            }
        } catch (e) { /* storage may be blocked: ignore */ }
    }

    // ---- progress: answered / remaining + navigator chips --------------------
    function updateProgress() {
        var all = questions();
        var total = all.length;
        var answered = 0;

        Array.prototype.forEach.call(all, function (q, index) {
            var done = isAnswered(q);
            if (done) {
                answered++;
            }
            if (chips[index]) {
                chips[index].classList.toggle('chip-answered', done);
            }
        });

        if (answeredElement) { answeredElement.textContent = answered; }
        if (remainingElement) { remainingElement.textContent = total - answered; }
        if (progressBar) { progressBar.style.width = (total ? (answered * 100 / total) : 0) + '%'; }
    }

    form.addEventListener('change', function (event) {
        var fieldset = event.target.closest ? event.target.closest('fieldset.question') : null;
        if (fieldset) {
            fieldset.classList.remove('question-missing');
        }
        updateProgress();
    });

    updateProgress();

    // ---- sending the form ------------------------------------------------------
    function hideDialog() {
        if (overlay) {
            overlay.hidden = true;
        }
    }

    function sendForm() {
        if (submitted) {
            return;
        }
        submitted = true;
        clearStoredTimer();
        if (submitButton) {
            submitButton.disabled = true;
        }
        hideDialog();
        form.submit();
    }

    // ---- confirmation dialog ---------------------------------------------------
    function showDialog(missingCount) {
        confirmText.textContent = 'You left ' + missingCount + ' question' + (missingCount === 1 ? '' : 's') +
            ' unanswered. Do you want to submit anyway?';
        overlay.hidden = false;
        backButton.focus();
    }

    function goBackToQuestions() {
        hideDialog();
        var missing = unansweredQuestions();
        missing.forEach(function (q) { q.classList.add('question-missing'); });
        if (missing.length > 0) {
            missing[0].scrollIntoView({ behavior: 'smooth', block: 'center' });
        }
    }

    form.addEventListener('submit', function (event) {
        if (submitted) {
            return;
        }

        var missing = unansweredQuestions().length;
        if (missing > 0) {
            event.preventDefault();
            showDialog(missing);
            return;
        }

        submitted = true;
        clearStoredTimer();
        if (submitButton) {
            submitButton.disabled = true;
        }
    });

    backButton.addEventListener('click', goBackToQuestions);
    submitAnywayButton.addEventListener('click', sendForm);

    overlay.addEventListener('click', function (event) {
        if (event.target === overlay) {
            goBackToQuestions();
        }
    });

    document.addEventListener('keydown', function (event) {
        if (event.key === 'Escape' && !overlay.hidden) {
            goBackToQuestions();
        }
    });

    // Do not lose the exam by accident (refresh / back / closing the tab).
    // The text of this browser dialog cannot be customised.
    window.addEventListener('beforeunload', function (event) {
        if (!submitted) {
            event.preventDefault();
            event.returnValue = '';
        }
    });

    // ---- timer -------------------------------------------------------------------
    var minutes = parseInt(timerElement.getAttribute('data-minutes'), 10);
    if (isNaN(minutes) || minutes <= 0) {
        return;
    }

    var durationMs = minutes * 60 * 1000;
    var endAt = null;

    // Reuse the end time saved by an earlier load of this same exam (refresh), if it is plausible.
    try {
        var saved = storageKey ? window.localStorage.getItem(storageKey) : null;
        var savedNumber = saved ? parseInt(saved, 10) : NaN;
        if (!isNaN(savedNumber) && savedNumber <= Date.now() + durationMs + 60000) {
            endAt = savedNumber;
        }
    } catch (e) { /* ignore */ }

    if (endAt === null) {
        endAt = Date.now() + durationMs;
        try {
            if (storageKey) {
                window.localStorage.setItem(storageKey, String(endAt));
            }
        } catch (e) { /* ignore */ }
    }

    var handle;

    function render(remainingSeconds) {
        timerElement.textContent = pad(Math.floor(remainingSeconds / 60)) + ':' + pad(remainingSeconds % 60);
        if (remainingSeconds <= 60) {
            timerElement.classList.add('timer-warning');
        }
    }

    function tick() {
        var remaining = Math.max(0, Math.round((endAt - Date.now()) / 1000));
        render(remaining);

        if (remaining <= 0) {
            window.clearInterval(handle);
            sendForm(); // time is over: send whatever was answered
        }
    }

    handle = window.setInterval(tick, 1000);
    tick();
})();
