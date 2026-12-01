// lightbox for gallery tiles
document.addEventListener('click', function (e) {
  var t = e.target.closest('.tile');
  if (t) {
    var img = t.querySelector('img');
    if (img) { openLB(img.src, (t.querySelector('.cap') || {}).textContent || ''); e.preventDefault(); }
  }
});
function openLB(src, cap) {
  var lb = document.getElementById('lb'); if (!lb) return;
  lb.querySelector('img').src = src;
  lb.querySelector('.cap').textContent = cap || '';
  lb.classList.add('open');
}
document.addEventListener('keydown', function (e) {
  if (e.key === 'Escape') { var lb = document.getElementById('lb'); if (lb) lb.classList.remove('open'); }
});
// front-page slideshow: crossfade, auto-advance, arrows, pause on hover
(function () {
  var s = document.getElementById('heroSlider');
  if (!s) return;
  var slides = [].slice.call(s.querySelectorAll('.slide'));
  if (!slides.length) return;
  var speed = parseInt(s.getAttribute('data-speed') || '11000', 10), i = 0, timer = null;
  function show(k) { i = (k + slides.length) % slides.length; slides.forEach(function (sl, j) { sl.classList.toggle('active', j === i); }); }
  function next() { show(i + 1); }
  function prev() { show(i - 1); }
  function start() { if (timer) clearInterval(timer); timer = setInterval(next, speed); }
  function stop() { if (timer) { clearInterval(timer); timer = null; } }
  var startIdx = Math.floor(Math.random() * slides.length);
  s.classList.add('no-anim');
  show(startIdx);
  requestAnimationFrame(function () { requestAnimationFrame(function () { s.classList.remove('no-anim'); }); });
  start();
  var nx = s.querySelector('.arrow.next'), pv = s.querySelector('.arrow.prev');
  if (nx) nx.onclick = function () { next(); start(); };
  if (pv) pv.onclick = function () { prev(); start(); };
  s.addEventListener('mouseenter', stop);
  s.addEventListener('mouseleave', start);
})();
