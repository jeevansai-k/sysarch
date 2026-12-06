// Sysarch site. Small, dependency-free.
// The review deck follows Apple's fluid-interface rules: 1:1 tracking from
// the grab point, interruptible springs that start from the live value,
// velocity handoff at release, momentum projection to choose the outcome,
// and rubber-banding where the card has nowhere to go.
(() => {
  'use strict';
  document.documentElement.classList.add('js');
  const reduceMotion = matchMedia('(prefers-reduced-motion: reduce)');

  // ---------- Nav edge appears only once content scrolls under it ----------
  const nav = document.querySelector('.nav');
  const onScroll = () => nav.classList.toggle('is-scrolled', scrollY > 8);
  addEventListener('scroll', onScroll, { passive: true });
  onScroll();

  // ---------- Reveal on scroll ----------
  const io = new IntersectionObserver(
    (entries) => {
      for (const e of entries) {
        if (e.isIntersecting) {
          e.target.classList.add('is-in');
          io.unobserve(e.target);
        }
      }
    },
    { rootMargin: '0px 0px -8% 0px', threshold: 0.08 },
  );
  document.querySelectorAll('.reveal').forEach((el) => io.observe(el));

  // ---------- Spring: damping ratio + response (Apple's parameters) ----------
  class Spring {
    constructor(value = 0) {
      this.value = value;
      this.velocity = 0;
      this.target = value;
      this.damping = 1;
      this.response = 0.4;
    }
    to(target, { damping = 1, response = 0.4, velocity } = {}) {
      this.target = target;
      this.damping = damping;
      this.response = response;
      if (velocity !== undefined) this.velocity = velocity; // handoff
    }
    step(dt) {
      const k = (2 * Math.PI / this.response) ** 2;
      const c = (4 * Math.PI * this.damping) / this.response;
      // Semi-implicit Euler in small sub-steps for stability.
      const n = Math.ceil(dt / (1 / 240));
      const h = dt / n;
      for (let i = 0; i < n; i++) {
        const a = -k * (this.value - this.target) - c * this.velocity;
        this.velocity += a * h;
        this.value += this.velocity * h;
      }
    }
    get atRest() {
      return Math.abs(this.velocity) < 2 && Math.abs(this.value - this.target) < 0.5;
    }
    settle() {
      this.value = this.target;
      this.velocity = 0;
    }
  }

  // Apple's momentum projection (Designing Fluid Interfaces sample code).
  const project = (v, rate = 0.998) => ((v / 1000) * rate) / (1 - rate);
  // Progressive resistance past a boundary.
  const rubberband = (x, dim, c = 0.55) => (x * dim * c) / (dim + c * Math.abs(x));

  // ---------- Review deck ----------
  const CARDS = [
    {
      q: 'Why put a cache in front of a database?',
      a: 'To serve repeated reads from memory: lower latency and less load. The price is staleness, so you must choose how entries expire.',
    },
    {
      q: 'What does a load balancer give you besides spreading traffic?',
      a: 'Health checks that take failing servers out of rotation, and room to add capacity without clients noticing.',
    },
    {
      q: 'What is replication lag?',
      a: 'The delay before a write on the leader reaches a follower. Reads from that follower can be stale until it catches up.',
    },
    {
      q: 'Why watch p99 latency instead of the average?',
      a: 'The average hides the slow tail. p99 shows what the slowest 1 in 100 requests feel like, often for your busiest users.',
    },
    {
      q: 'What makes an API request idempotent?',
      a: 'Sending it twice has the same effect as sending it once, so a client can safely retry after a timeout.',
    },
  ];

  const stack = document.getElementById('deck-stack');
  const status = document.getElementById('deck-status');
  const buttons = document.querySelectorAll('[data-rate]');
  if (!stack) return;

  let queue = CARDS.map((c, i) => ({ ...c, id: i }));
  let known = 0;
  let top = null; // { el, x, y, revealed }
  let raf = 0;
  let last = 0;

  const say = (text) => { status.textContent = text; };

  function cardEl(card, depth) {
    const el = document.createElement('article');
    el.className = 'card';
    el.setAttribute('aria-roledescription', 'review card');
    el.innerHTML =
      '<span class="card__stamp card__stamp--again" aria-hidden="true">AGAIN</span>' +
      '<span class="card__stamp card__stamp--good" aria-hidden="true">GOT IT</span>' +
      '<p class="card__label">Question</p>' +
      `<p class="card__q"></p><p class="card__tap">Tap to show the answer</p><p class="card__a"></p>`;
    el.querySelector('.card__q').textContent = card.q;
    el.querySelector('.card__a').textContent = card.a;
    el.style.zIndex = String(10 - depth);
    el.style.transform = restingTransform(depth);
    if (depth > 0) {
      el.setAttribute('aria-hidden', 'true');
    } else {
      el.tabIndex = 0;
      el.setAttribute('aria-label', `Question: ${card.q}. Press Space to show the answer.`);
    }
    return el;
  }

  const restingTransform = (depth) =>
    `translate3d(0, ${depth * 14}px, 0) scale(${1 - depth * 0.05})`;

  function render() {
    cancelAnimationFrame(raf);
    stack.replaceChildren();
    if (queue.length === 0) {
      const done = document.createElement('div');
      done.className = 'deck__done';
      done.innerHTML = '<strong>All caught up.</strong><p class="hint">That is a Sysarch review session. <a href="#" id="deck-again">Try again</a></p>';
      stack.append(done);
      done.querySelector('#deck-again').addEventListener('click', (e) => {
        e.preventDefault();
        queue = CARDS.map((c, i) => ({ ...c, id: i }));
        known = 0;
        render();
      });
      buttons.forEach((b) => (b.disabled = true));
      say(`Done: you knew ${known} of ${CARDS.length}.`);
      top = null;
      return;
    }
    buttons.forEach((b) => (b.disabled = false));
    const visible = queue.slice(0, 3);
    for (let i = visible.length - 1; i >= 0; i--) stack.append(cardEl(visible[i], i));
    const el = stack.lastElementChild;
    top = { el, card: queue[0], x: new Spring(0), y: new Spring(0), revealed: false, leaving: null };
    attach(top);
    say(`${queue.length} ${queue.length === 1 ? 'card' : 'cards'} to review`);
  }

  function paint(t) {
    const w = stack.clientWidth;
    const x = t.x.value;
    const rot = (x / w) * 12;
    t.el.style.transform = `translate3d(${x}px, ${t.y.value}px, 0) rotate(${rot}deg)`;
    const p = Math.min(1, Math.abs(x) / (w * 0.35));
    t.el.querySelector('.card__stamp--good').style.opacity = x > 0 ? p : 0;
    t.el.querySelector('.card__stamp--again').style.opacity = x < 0 ? p : 0;
  }

  function loop(now) {
    const dt = Math.min(0.05, (now - last) / 1000 || 1 / 60);
    last = now;
    const t = top;
    if (!t) return;
    t.x.step(dt);
    t.y.step(dt);
    paint(t);
    const w = stack.clientWidth;
    if (t.leaving && Math.abs(t.x.value) > w * 1.3) return finish(t);
    if (t.x.atRest && t.y.atRest && !t.leaving) {
      t.x.settle();
      t.y.settle();
      paint(t);
      return;
    }
    raf = requestAnimationFrame(loop);
  }

  function run() {
    cancelAnimationFrame(raf);
    last = performance.now();
    raf = requestAnimationFrame(loop);
  }

  function reveal(t) {
    if (t.revealed) return;
    t.revealed = true;
    t.el.classList.add('is-revealed');
    t.el.setAttribute('aria-label', `Question: ${t.card.q}. Answer: ${t.card.a}. Press Right arrow if you knew it, Left arrow to see it again.`);
    say(`Answer: ${t.card.a}`);
  }

  function rate(t, good, velocity = 0) {
    if (t.leaving) return;
    t.leaving = good ? 'good' : 'again';
    const w = stack.clientWidth;
    if (reduceMotion.matches) {
      // Gentle equivalent: a short cross-fade, no throw.
      t.el.style.transition = 'opacity 180ms ease';
      t.el.style.opacity = '0';
      setTimeout(() => finish(t), 190);
      return;
    }
    const dir = good ? 1 : -1;
    // Keep the flick's speed; give a programmatic rate a natural toss.
    const v = velocity !== 0 ? velocity : dir * 1800;
    t.x.to(dir * w * 1.6, { damping: 1, response: 0.45, velocity: v });
    t.y.to(t.y.value + 30, { damping: 1, response: 0.45 });
    run();
  }

  function finish(t) {
    cancelAnimationFrame(raf);
    const card = queue.shift();
    if (t.leaving === 'good') known++;
    else queue.push(card); // "Again" comes back later in the session
    render();
    if (top) top.el.focus({ preventScroll: true });
  }

  function attach(t) {
    const el = t.el;
    let start = null; // { px, py, x0, y0 }
    let dragging = false;
    let history = [];

    el.addEventListener('pointerdown', (e) => {
      if (t.leaving) return;
      el.setPointerCapture(e.pointerId);
      cancelAnimationFrame(raf); // interrupt: hold the card exactly where it is
      start = { px: e.clientX, py: e.clientY, x0: t.x.value, y0: t.y.value };
      dragging = false;
      history = [{ x: e.clientX, y: e.clientY, t: e.timeStamp }];
    });

    el.addEventListener('pointermove', (e) => {
      if (!start) return;
      const dx = e.clientX - start.px;
      const dy = e.clientY - start.py;
      if (!dragging && Math.hypot(dx, dy) < 10) return; // hysteresis
      dragging = true;
      history.push({ x: e.clientX, y: e.clientY, t: e.timeStamp });
      if (history.length > 6) history.shift();
      t.x.value = start.x0 + dx; // 1:1, from where it was grabbed
      t.y.value = rubberband(start.y0 + dy, stack.clientHeight); // nowhere to go vertically
      t.x.velocity = t.y.velocity = 0;
      paint(t);
    });

    const end = (e) => {
      if (!start) return;
      const wasDrag = dragging;
      start = null;
      dragging = false;
      if (!wasDrag) {
        reveal(t);
        return;
      }
      // Release velocity from the last ~100 ms of movement.
      const recent = history.filter((p) => e.timeStamp - p.t < 100);
      const a = recent[0] || history[0];
      const b = history[history.length - 1];
      const dt = Math.max(1, b.t - a.t) / 1000;
      const vx = (b.x - a.x) / dt;
      const vy = (b.y - a.y) / dt;
      const w = stack.clientWidth;
      const landing = t.x.value + project(vx);
      if (Math.abs(landing) > w * 0.5) {
        if (!t.revealed) reveal(t);
        rate(t, landing > 0, vx);
      } else {
        // Not thrown far enough: return home, a little bounce because a
        // gesture with momentum preceded it.
        t.x.to(0, { damping: 0.8, response: 0.35, velocity: vx });
        t.y.to(0, { damping: 0.8, response: 0.35, velocity: vy });
        run();
      }
    };
    el.addEventListener('pointerup', end);
    el.addEventListener('pointercancel', end);

    el.addEventListener('keydown', (e) => {
      if (e.key === ' ' || e.key === 'Enter') { e.preventDefault(); reveal(t); }
      else if (e.key === 'ArrowRight') { e.preventDefault(); reveal(t); rate(t, true); }
      else if (e.key === 'ArrowLeft') { e.preventDefault(); reveal(t); rate(t, false); }
    });
  }

  buttons.forEach((b) =>
    b.addEventListener('click', () => {
      if (!top) return;
      const action = b.dataset.rate;
      if (action === 'reveal') reveal(top);
      else { reveal(top); rate(top, action === 'good'); }
    }),
  );

  render();
})();
