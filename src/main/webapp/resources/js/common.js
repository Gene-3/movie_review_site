/* 공통 토스트 알림 / 확인 모달 / 검색 자동완성 유틸 */

function showToast(message, type) {
	let container = document.getElementById('toast-container');
	if (!container) {
		container = document.createElement('div');
		container.id = 'toast-container';
		document.body.appendChild(container);
	}
	const toast = document.createElement('div');
	toast.className = 'toast toast-' + (type || 'info');
	toast.textContent = message;
	container.appendChild(toast);

	requestAnimationFrame(function() { toast.classList.add('show'); });

	setTimeout(function() {
		toast.classList.remove('show');
		setTimeout(function() { toast.remove(); }, 250);
	}, 2800);
}

function showConfirm(message) {
	return new Promise(function(resolve) {
		const overlay = document.createElement('div');
		overlay.className = 'modal-overlay';
		overlay.innerHTML =
			'<div class="modal-box">' +
				'<p>' + message + '</p>' +
				'<div class="modal-actions">' +
					'<button type="button" class="btn btn-outline btn-sm" data-action="cancel">취소</button>' +
					'<button type="button" class="btn btn-danger btn-sm" data-action="ok">확인</button>' +
				'</div>' +
			'</div>';
		document.body.appendChild(overlay);
		requestAnimationFrame(function() { overlay.classList.add('show'); });

		function close(result) {
			overlay.classList.remove('show');
			setTimeout(function() { overlay.remove(); }, 200);
			resolve(result);
		}

		overlay.querySelector('[data-action="ok"]').addEventListener('click', function() { close(true); });
		overlay.querySelector('[data-action="cancel"]').addEventListener('click', function() { close(false); });
		overlay.addEventListener('click', function(e) { if (e.target === overlay) close(false); });
	});
}

/**
 * 검색창에 자동완성 드롭다운을 연결한다.
 * inputId: 텍스트 입력 요소 id, listId: 결과를 렌더링할 컨테이너 id
 */
function initAutocomplete(inputId, listId, contextPath) {
	const input = document.getElementById(inputId);
	const list = document.getElementById(listId);
	if (!input || !list) return;

	let debounceTimer = null;

	input.addEventListener('input', function() {
		const q = input.value.trim();
		clearTimeout(debounceTimer);

		if (q.length < 1) {
			list.classList.remove('show');
			list.innerHTML = '';
			return;
		}

		debounceTimer = setTimeout(async function() {
			try {
				const res = await fetch(contextPath + '/movie/autocomplete?q=' + encodeURIComponent(q));
				const movies = await res.json();
				renderAutocomplete(movies, list, contextPath);
			} catch (e) {
				list.classList.remove('show');
			}
		}, 250);
	});

	document.addEventListener('click', function(e) {
		if (!list.contains(e.target) && e.target !== input) {
			list.classList.remove('show');
		}
	});
}

function renderAutocomplete(movies, list, contextPath) {
	if (!movies || movies.length === 0) {
		list.classList.remove('show');
		list.innerHTML = '';
		return;
	}

	list.innerHTML = movies.map(function(m) {
		const poster = m.posterUrl ? m.posterUrl : '';
		const img = poster
			? '<img src="' + poster + '" alt="">'
			: '<div class="autocomplete-item-noimg" style="width:32px;height:46px;background:var(--surface2);border-radius:3px;"></div>';
		const enTitle = (m.koreanTitle && m.koreanTitle !== m.title)
			? '<span class="ac-korean">(' + escapeHtml(m.title) + ')</span>' : '';
		return '<a class="autocomplete-item" href="' + contextPath + '/movie/' + m.no + '">' +
			img +
			'<span><span class="ac-title">' + escapeHtml(m.koreanTitle || m.title) + '</span>' +
			enTitle +
			'<span class="ac-year">' + m.releaseYear + '</span></span>' +
			'</a>';
	}).join('');

	list.classList.add('show');
}

function escapeHtml(text) {
	const div = document.createElement('div');
	div.textContent = text == null ? '' : text;
	return div.innerHTML;
}
