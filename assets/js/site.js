/* Portfolio — scripts communs (sans dépendance). */
(function () {
  'use strict';

  var root = document.documentElement;
  root.classList.remove('no-js');

  /* Textes de l'interface selon la langue de la page (fr | en) ------ */
  var LANG = (root.getAttribute('lang') || 'fr').slice(0, 2);
  var I18N = {
    fr: {
      menuOpen: 'Ouvrir le menu', menuClose: 'Fermer le menu', slide: 'Image {n} sur {t}',
      sending: 'Envoi en cours…', thanks: 'Merci, votre message a bien été envoyé !',
      success: 'Merci ! Votre message a bien été envoyé, je vous réponds rapidement.',
      notConfigured: 'Le formulaire n\'est pas encore configuré. Écrivez-moi directement à {mail}.',
      failed: 'L\'envoi a échoué. Réessayez ou écrivez-moi directement à {mail}.'
    },
    en: {
      menuOpen: 'Open menu', menuClose: 'Close menu', slide: 'Image {n} of {t}',
      sending: 'Sending…', thanks: 'Thank you, your message has been sent!',
      success: 'Thank you! Your message has been sent, I will get back to you shortly.',
      notConfigured: 'The form is not configured yet. Please email me directly at {mail}.',
      failed: 'Sending failed. Please try again or email me directly at {mail}.'
    }
  };
  function t(key, vars) {
    var str = (I18N[LANG] || I18N.fr)[key] || I18N.fr[key];
    if (vars) Object.keys(vars).forEach(function (k) { str = str.replace('{' + k + '}', vars[k]); });
    return str;
  }

  /* Langue choisie : mémorisée pour la page d'accueil racine ------------- */
  function initLang() {
    try { localStorage.setItem('portfolio-lang', LANG); } catch (e) { /* stockage indisponible */ }
  }

  /* Thème clair / sombre ------------------------------------------------ */
  function initTheme() {
    var btn = document.getElementById('theme-toggle');
    if (!btn) return;
    btn.addEventListener('click', function () {
      var next = root.getAttribute('data-theme') === 'light' ? 'dark' : 'light';
      root.setAttribute('data-theme', next);
      try { localStorage.setItem('portfolio-theme', next); } catch (e) { /* stockage indisponible */ }
    });
  }

  /* Navigation mobile ---------------------------------------------------- */
  function initNav() {
    var toggle = document.getElementById('nav-toggle');
    var nav = document.getElementById('site-nav');
    if (!toggle || !nav) return;

    function setOpen(open) {
      nav.classList.toggle('is-open', open);
      toggle.setAttribute('aria-expanded', String(open));
      toggle.setAttribute('aria-label', open ? t('menuClose') : t('menuOpen'));
    }

    toggle.addEventListener('click', function () {
      setOpen(toggle.getAttribute('aria-expanded') !== 'true');
    });
    nav.addEventListener('click', function (e) {
      if (e.target.closest('a')) setOpen(false);
    });
    document.addEventListener('keydown', function (e) {
      if (e.key === 'Escape') setOpen(false);
    });
    window.addEventListener('resize', function () {
      if (window.innerWidth > 960) setOpen(false);
    });
  }

  /* Ombre de l'en-tête au défilement ------------------------------------ */
  function initHeader() {
    var header = document.querySelector('.site-header');
    if (!header) return;
    function update() { header.classList.toggle('is-scrolled', window.scrollY > 8); }
    update();
    window.addEventListener('scroll', update, { passive: true });
  }

  /* Apparition au défilement --------------------------------------------- */
  function initReveal() {
    var items = document.querySelectorAll('.reveal');
    if (!items.length) return;
    if (!('IntersectionObserver' in window)) {
      items.forEach(function (el) { el.classList.add('active'); });
      return;
    }
    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (entry.isIntersecting) {
          entry.target.classList.add('active');
          observer.unobserve(entry.target);
        }
      });
    }, { threshold: 0.08, rootMargin: '0px 0px -40px 0px' });
    items.forEach(function (el) { observer.observe(el); });
  }

  /* Compteurs ------------------------------------------------------------ */
  function initCounters() {
    var counters = document.querySelectorAll('[data-count]');
    if (!counters.length || !('IntersectionObserver' in window)) return;
    var reduce = window.matchMedia('(prefers-reduced-motion: reduce)').matches;

    function run(el) {
      var target = parseInt(el.getAttribute('data-count'), 10);
      var suffix = el.getAttribute('data-suffix') || '';
      if (reduce) { el.textContent = target + suffix; return; }
      var start = performance.now();
      function step(now) {
        var p = Math.min((now - start) / 1400, 1);
        el.textContent = Math.round(target * (1 - Math.pow(1 - p, 3))) + suffix;
        if (p < 1) requestAnimationFrame(step);
      }
      requestAnimationFrame(step);
    }

    var observer = new IntersectionObserver(function (entries) {
      entries.forEach(function (entry) {
        if (entry.isIntersecting) { run(entry.target); observer.unobserve(entry.target); }
      });
    }, { threshold: 0.4 });
    counters.forEach(function (el) { observer.observe(el); });
  }

  /* Carrousels des études de cas ---------------------------------------- */
  function initSliders() {
    document.querySelectorAll('[data-slider]').forEach(function (slider) {
      var track = slider.querySelector('.slides');
      if (!track) return;
      var slides = track.querySelectorAll('.slide');
      var prev = slider.querySelector('.slider-control.prev');
      var next = slider.querySelector('.slider-control.next');
      var dots = slider.querySelector('.slider-dots');
      var index = 0;
      var count = slides.length;

      // Encapsule la piste dans un viewport pour masquer le débordement.
      if (!track.parentElement.classList.contains('slides-viewport')) {
        var viewport = document.createElement('div');
        viewport.className = 'slides-viewport';
        track.parentNode.insertBefore(viewport, track);
        viewport.appendChild(track);
      }

      if (count <= 1) { slider.classList.add('is-single'); return; }

      function go(i) {
        index = (i + count) % count;
        track.style.transform = 'translateX(-' + index * 100 + '%)';
        if (dots) {
          dots.querySelectorAll('button').forEach(function (d, di) {
            d.classList.toggle('active', di === index);
            d.setAttribute('aria-current', di === index ? 'true' : 'false');
          });
        }
      }

      if (dots) {
        dots.innerHTML = '';
        for (var i = 0; i < count; i++) {
          (function (n) {
            var b = document.createElement('button');
            b.type = 'button';
            b.setAttribute('aria-label', t('slide', { n: n + 1, t: count }));
            b.addEventListener('click', function () { go(n); });
            dots.appendChild(b);
          })(i);
        }
      }
      if (prev) prev.addEventListener('click', function () { go(index - 1); });
      if (next) next.addEventListener('click', function () { go(index + 1); });
      slider.addEventListener('keydown', function (e) {
        if (e.key === 'ArrowLeft') go(index - 1);
        if (e.key === 'ArrowRight') go(index + 1);
      });
      go(0);
    });
  }

  /* Formulaire de contact → client mail --------------------------------- */
  function initContactForm() {
    var form = document.getElementById('contact-form');
    if (!form) return;
    var endpoint = form.getAttribute('data-endpoint');
    var button = form.querySelector('.form-submit');
    var label = button && button.querySelector('.btn-label');
    var status = form.querySelector('.form-status');
    var idleText = label ? label.textContent : '';

    function setStatus(type, html) {
      status.className = 'form-status' + (type ? ' is-' + type : '');
      status.innerHTML = html;
    }
    function setBusy(busy) {
      if (!button) return;
      button.disabled = busy;
      if (label) label.textContent = busy ? t('sending') : idleText;
    }

    form.addEventListener('submit', function (e) {
      e.preventDefault();
      var get = function (name) { return (form.elements[name] && form.elements[name].value || '').trim(); };
      var fallback = '<a href="mailto:abderrahmanelouali2@gmail.com">abderrahmanelouali2@gmail.com</a>';
      var key = form.getAttribute('data-key') || '';

      // Robot détecté (champ piège rempli) : on simule un succès sans rien envoyer
      if (get('botcheck')) { form.reset(); setStatus('success', t('thanks')); return; }
      if (!endpoint || !window.fetch || !/^[0-9a-f-]{36}$/i.test(key)) {
        setStatus('error', t('notConfigured', { mail: fallback }));
        return;
      }

      setBusy(true);
      setStatus('', '');
      fetch(endpoint, {
        method: 'POST',
        headers: { 'Content-Type': 'application/json', Accept: 'application/json' },
        body: JSON.stringify({
          access_key: key,
          subject: 'Portfolio — ' + get('subject'),
          from_name: 'Portfolio Abderrahman El Ouali',
          name: get('name'),
          email: get('email'),
          sujet: get('subject'),
          message: get('message')
        })
      })
        .then(function (res) { return res.json().catch(function () { return {}; }).then(function (data) { return { ok: res.ok, data: data }; }); })
        .then(function (r) {
          if (r.ok && String(r.data.success) === 'true') {
            form.reset();
            setStatus('success', '<i class="fas fa-check-circle"></i> ' + t('success'));
          } else {
            throw new Error(r.data.message || 'Erreur');
          }
        })
        .catch(function () {
          setStatus('error', '<i class="fas fa-exclamation-circle"></i> ' + t('failed', { mail: fallback }));
        })
        .then(function () { setBusy(false); });
    });
  }

  /* Année courante dans le pied de page ---------------------------------- */
  function initYear() {
    var y = String(new Date().getFullYear());
    document.querySelectorAll('[data-year]').forEach(function (el) { el.textContent = y; });
  }

  function init() {
    initLang();
    initTheme();
    initNav();
    initHeader();
    initReveal();
    initCounters();
    initSliders();
    initContactForm();
    initYear();
  }

  if (document.readyState === 'loading') document.addEventListener('DOMContentLoaded', init);
  else init();
})();
