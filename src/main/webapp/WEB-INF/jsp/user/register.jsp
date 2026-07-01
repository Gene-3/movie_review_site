<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>회원가입 - MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>

	<header class="navbar">
		<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
		<nav>
			<a href="${pageContext.request.contextPath}/movie">Home</a>
			<a href="${pageContext.request.contextPath}/user/login" class="btn btn-primary btn-sm">로그인</a>
		</nav>
	</header>

	<div class="container">
		<div class="auth-container">
			<h2>회원가입</h2>
			<p class="subtitle">아이디와 비밀번호로 가입하세요</p>

			<div class="form-group">
				<label for="reg-username">아이디</label>
				<input type="text" id="reg-username" placeholder="아이디를 입력하세요" class="form-input">
			</div>
			<div class="form-group">
				<label for="reg-nickname">닉네임</label>
				<input type="text" id="reg-nickname" placeholder="표시될 이름을 입력하세요" class="form-input">
			</div>
			<div class="form-group">
				<label for="reg-password">비밀번호</label>
				<input type="password" id="reg-password" placeholder="비밀번호를 입력하세요" class="form-input">
			</div>
			<div class="form-group">
				<label for="reg-password2">비밀번호 확인</label>
				<input type="password" id="reg-password2" placeholder="비밀번호를 다시 입력하세요" class="form-input">
			</div>

			<div class="form-group" style="border-top:1px solid var(--border-light); padding-top:1rem; margin-top:0.5rem;">
				<label style="display:flex; align-items:center; gap:0.5rem; cursor:pointer;">
					<input type="checkbox" id="reg-want-face" style="width:auto;"> 얼굴 로그인도 함께 등록 (선택)
				</label>
				<p style="color:#868e96; font-size:0.82rem; margin-top:0.4rem;">체크하면 비밀번호와 함께 얼굴도 등록되어, 나중에 얼굴로도 로그인할 수 있습니다.</p>
			</div>

			<div id="reg-face-area" style="display:none;">
				<p id="reg-face-status" class="alert alert-info">카메라 시작 중...</p>
				<div class="webcam-container">
					<video id="reg-webcam" autoplay playsinline></video>
					<canvas id="reg-canvas" style="display:none;"></canvas>
				</div>
				<button type="button" id="reg-face-capture-btn" class="capture-btn" title="얼굴 캡처"></button>
			</div>

			<button id="pw-register-btn" class="btn btn-primary" style="width:100%; padding:0.8rem; font-size:1.1rem; margin-top:0.5rem;">
				회원가입
			</button>

			<p style="text-align:center; margin-top:1.5rem; color:#868e96; font-size:0.85rem;">
				이미 계정이 있으신가요?
				<a href="${pageContext.request.contextPath}/user/login" style="color:var(--accent);">로그인</a>
			</p>
		</div>
	</div>

<script type="text/javascript">
	const contextPath = '${pageContext.request.contextPath}';

	document.addEventListener("DOMContentLoaded", function() {
		// ===== 얼굴 함께 등록 (선택) =====
		let regFaceImage = null, regCamStarted = false;
		const regVideo = document.getElementById('reg-webcam');
		const regCanvas = document.getElementById('reg-canvas');

		function regStatus(t, type) {
			const el = document.getElementById('reg-face-status');
			el.style.display = 'block';
			el.className = 'alert alert-' + (type === 'success' ? 'success' : (type === 'info' ? 'info' : 'error'));
			el.textContent = t;
		}
		function regCapImg() {
			regCanvas.width = regVideo.videoWidth;
			regCanvas.height = regVideo.videoHeight;
			regCanvas.getContext('2d').drawImage(regVideo, 0, 0);
			return regCanvas.toDataURL('image/jpeg', 0.8).split(',')[1];
		}
		function regSleep(ms) { return new Promise(function(r) { setTimeout(r, ms); }); }

		document.getElementById('reg-want-face').addEventListener('change', async function() {
			const area = document.getElementById('reg-face-area');
			if (this.checked) {
				area.style.display = 'block';
				if (!regCamStarted) {
					try {
						const stream = await navigator.mediaDevices.getUserMedia({ video: { width: 640, height: 480, facingMode: 'user' } });
						regVideo.srcObject = stream; await regVideo.play(); regCamStarted = true;
						regStatus('카메라 준비 완료! 캡처 버튼을 눌러 얼굴을 등록하세요.', 'success');
					} catch (e) { regStatus('카메라 접근이 거부되었습니다. 권한을 허용해주세요.', 'error'); }
				}
			} else {
				area.style.display = 'none';
				regFaceImage = null;
			}
		});

		document.getElementById('reg-face-capture-btn').addEventListener('click', async function() {
			if (!regCamStarted) { regStatus('카메라가 준비되지 않았습니다.', 'error'); return; }
			const btn = this; btn.disabled = true;
			try {
				regStatus('얼굴 확인 중...', 'info');
				const img = regCapImg();
				const res = await fetch(contextPath + '/user/check/face', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ image: img }) });
				const chk = await res.json();
				if (!chk.valid) { regFaceImage = null; btn.style.background = 'var(--danger)'; regStatus(chk.message || '얼굴이 감지되지 않았습니다.', 'error'); btn.disabled = false; return; }
				btn.style.background = 'var(--gold)';
				const liveOk = await regLiveness();
				if (!liveOk) { regFaceImage = null; btn.style.background = 'var(--danger)'; regStatus('라이브니스 확인 실패. 다시 시도해주세요.', 'error'); btn.disabled = false; return; }
				let valid = null;
				for (let i = 0; i < 5; i++) {
					const im = regCapImg();
					const r = await fetch(contextPath + '/user/check/face', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ image: im }) });
					if ((await r.json()).valid) { valid = im; break; }
					await regSleep(400);
				}
				if (!valid) { regFaceImage = null; btn.style.background = 'var(--danger)'; regStatus('정면을 바라본 상태로 다시 시도해주세요.', 'error'); btn.disabled = false; return; }
				regFaceImage = valid; btn.style.background = 'var(--success)';
				regStatus('얼굴 캡처 완료! 회원가입 버튼을 누르면 비밀번호와 얼굴이 함께 등록됩니다.', 'success');
			} catch (e) { regFaceImage = null; btn.style.background = 'var(--danger)'; regStatus('Face API 서버 연결 실패. 서버가 실행 중인지 확인해주세요.', 'error'); }
			btn.disabled = false;
		});

		async function regLiveness() {
			regStatus('정면을 바라봐주세요...', 'info');
			await regSleep(600);
			const baseImg = regCapImg();
			const poseRes = await fetch(contextPath + '/user/pose', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ image: baseImg }) });
			const pose = await poseRes.json();
			if (!pose.success) { regStatus(pose.message || '얼굴을 인식할 수 없습니다', 'error'); return false; }
			const baseline = pose.ratio;
			regStatus('고개를 왼쪽으로 돌려주세요', 'info');
			if (!await regPoll(baseline, 'left', 6000)) { regStatus('왼쪽 회전이 감지되지 않았습니다', 'error'); return false; }
			regStatus('이제 오른쪽으로 돌려주세요', 'info');
			if (!await regPoll(baseline, 'right', 6000)) { regStatus('오른쪽 회전이 감지되지 않았습니다', 'error'); return false; }
			regStatus('다시 정면을 바라봐주세요...', 'info');
			await regSleep(1000);
			return true;
		}
		function regPoll(baselineRatio, direction, timeoutMs) {
			return new Promise(function(resolve) {
				const start = Date.now();
				const timer = setInterval(async function() {
					if (Date.now() - start > timeoutMs) { clearInterval(timer); resolve(false); return; }
					try {
						const img = regCapImg();
						const res = await fetch(contextPath + '/user/check/turn', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify({ image: img, baselineRatio: baselineRatio, direction: direction }) });
						if ((await res.json()).detected) { clearInterval(timer); resolve(true); }
					} catch (e) {}
				}, 300);
			});
		}

		// 회원가입
		document.getElementById('pw-register-btn').addEventListener('click', async function() {
			const username = document.getElementById('reg-username').value.trim();
			const nickname = document.getElementById('reg-nickname').value.trim();
			const password = document.getElementById('reg-password').value;
			const password2 = document.getElementById('reg-password2').value;

			if (!username || !nickname || !password) {
				showMessage('모든 필드를 입력해주세요.', 'error');
				return;
			}
			if (password !== password2) {
				showMessage('비밀번호가 일치하지 않습니다.', 'error');
				return;
			}
			if (password.length < 4) {
				showMessage('비밀번호는 4자 이상이어야 합니다.', 'error');
				return;
			}
			if (document.getElementById('reg-want-face').checked && !regFaceImage) {
				showMessage('얼굴 등록을 선택하셨습니다. 먼저 캡처 버튼으로 얼굴을 캡처하거나, 체크를 해제해주세요.', 'error');
				return;
			}

			this.disabled = true;
			this.textContent = '등록 중...';

			try {
				const response = await fetch(contextPath + '/user/register', {
					method: 'POST',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({ type: 'password', username: username, nickname: nickname, password: password, image: regFaceImage })
				});
				const result = await response.json();

				if (result.success) {
					showMessage('회원가입 성공! 리다이렉트 중...', 'success');
					setTimeout(function() { location.href = contextPath + '/movie'; }, 1500);
				} else {
					showMessage(result.message || '회원가입 실패', 'error');
				}
			} catch (e) {
				showMessage('서버 오류가 발생했습니다.', 'error');
			}

			this.disabled = false;
			this.textContent = '회원가입';
		});
	});

	function showMessage(text, type) {
		let msgEl = document.getElementById('auth-message');
		if (!msgEl) {
			msgEl = document.createElement('div');
			msgEl.id = 'auth-message';
			document.querySelector('.auth-container').prepend(msgEl);
		}
		msgEl.className = 'alert alert-' + (type === 'success' ? 'success' : (type === 'info' ? 'info' : 'error'));
		msgEl.textContent = text;
	}
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
