(() => {
  'use strict';

  const playButton = document.querySelector('#play');
  const stage = document.querySelector('#stage');

  if (!(playButton instanceof HTMLButtonElement) || !(stage instanceof HTMLElement)) return;

  playButton.addEventListener('click', () => {
    const frame = document.createElement('iframe');
    frame.className = 'video';
    frame.title = 'Rick Astley — Never Gonna Give You Up';
    frame.src = 'https://www.youtube-nocookie.com/embed/dQw4w9WgXcQ?autoplay=1&rel=0';
    frame.allow = 'autoplay; encrypted-media; picture-in-picture';
    frame.allowFullscreen = true;
    frame.referrerPolicy = 'strict-origin-when-cross-origin';
    stage.replaceChildren(frame);
    playButton.disabled = true;
    playButton.querySelector('span:last-child').textContent = 'Fate accepted';
  }, { once: true });
})();
