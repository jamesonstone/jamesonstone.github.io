(() => {
  const { collector, blogPath } = document.currentScript.dataset;

  function recordView() {
    if (document.visibilityState !== 'visible') return;
    document.removeEventListener('visibilitychange', recordView);

    const path = new URL(blogPath, window.location.origin).pathname;
    const endpoint = new URL('/collect', collector);
    endpoint.searchParams.set('path', path);
    void fetch(endpoint, {
      method: 'POST',
      credentials: 'omit',
      keepalive: true,
      referrerPolicy: 'no-referrer',
    }).catch(() => {});
  }

  document.addEventListener('visibilitychange', recordView);
  recordView();
})();
