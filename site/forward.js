/* docs.openlitfass.org/ leads on to the newest released version; links to
   pages at the top level (/?page=setup#docker-compose) keep working. A page
   that only the version in preparation has leads there. */
(function () {
	'use strict';
	var data = document.documentElement.dataset;
	var latest = 'v' + data.latest + '/';
	var page = new URLSearchParams(window.location.search).get('page');

	function go(folder) {
		window.location.replace(folder + window.location.search + window.location.hash);
	}

	if (!page || !data.preparation || !/^[a-z0-9-]+$/.test(page)) {
		go(latest);
		return;
	}
	fetch(latest + 'pages/' + page + '.md', { method: 'HEAD' }).then(function (r) {
		go(r.ok ? latest : 'v' + data.preparation + '/');
	}, function () { go(latest); });
})();
