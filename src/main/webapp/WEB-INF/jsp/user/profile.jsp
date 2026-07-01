<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>프로필 설정 - MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>

<header class="navbar">
	<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
	<nav>
		<a href="${pageContext.request.contextPath}/movie">홈</a>
		<a href="${pageContext.request.contextPath}/user/mypage" class="btn btn-outline btn-sm">마이페이지</a>
		<a href="${pageContext.request.contextPath}/user/logout" class="btn btn-outline btn-sm">로그아웃</a>
	</nav>
</header>

<div class="container">
	<div class="auth-container">
		<h2>프로필 설정</h2>
		<p class="subtitle">닉네임 또는 비밀번호를 변경할 수 있습니다</p>

		<div class="form-group">
			<label>아이디</label>
			<input type="text" value="${sessionScope.loginUser.username}" class="form-input" disabled>
		</div>

		<hr style="border:none; border-top:1px solid var(--border-light); margin:1.5rem 0;">

		<h3 style="font-size:1.1rem; margin-bottom:1rem;">닉네임 변경</h3>
		<div class="form-group">
			<label for="new-nickname">새 닉네임</label>
			<input type="text" id="new-nickname" value="${sessionScope.loginUser.nickname}" class="form-input">
		</div>
		<button class="btn btn-primary" onclick="changeNickname()" style="margin-bottom:2rem;">닉네임 변경</button>

		<hr style="border:none; border-top:1px solid var(--border-light); margin:1.5rem 0;">

		<h3 style="font-size:1.1rem; margin-bottom:1rem;">비밀번호 변경</h3>
		<div class="form-group">
			<label for="current-password">현재 비밀번호</label>
			<input type="password" id="current-password" placeholder="현재 비밀번호" class="form-input">
		</div>
		<div class="form-group">
			<label for="new-password">새 비밀번호</label>
			<input type="password" id="new-password" placeholder="새 비밀번호" class="form-input">
		</div>
		<div class="form-group">
			<label for="new-password2">새 비밀번호 확인</label>
			<input type="password" id="new-password2" placeholder="새 비밀번호 확인" class="form-input">
		</div>
		<button class="btn btn-primary" onclick="changePassword()">비밀번호 변경</button>

		<hr style="border:none; border-top:1px solid var(--border-light); margin:1.5rem 0;">

		<h3 style="font-size:1.1rem; margin-bottom:1rem;">얼굴 로그인 등록</h3>
		<c:choose>
			<c:when test="${sessionScope.loginUser.faceRegistered == 'Y'}">
				<div class="alert alert-success" style="margin-bottom:1rem;">✓ 얼굴이 등록되어 있습니다. 얼굴로 로그인할 수 있어요. 다시 등록하면 얼굴 정보가 갱신됩니다.</div>
			</c:when>
			<c:otherwise>
				<p style="color:var(--text-muted); margin-bottom:1rem; font-size:0.9rem;">얼굴을 등록하면 비밀번호 없이 얼굴로도 로그인할 수 있습니다.</p>
			</c:otherwise>
		</c:choose>

		<p id="face-status" class="alert alert-info" style="display:none;"></p>
		<button type="button" id="face-start-btn" class="btn btn-outline" style="margin-bottom:1rem;">📷 카메라 켜기</button>

		<div id="face-cam-area" style="display:none;">
			<div class="webcam-container">
				<video id="webcam" autoplay playsinline></video>
				<canvas id="canvas" style="display:none;"></canvas>
			</div>
			<button type="button" id="face-capture-btn" class="capture-btn" title="얼굴 캡처"></button>
			<button type="button" id="face-register-btn" class="btn btn-primary" style="width:100%;">얼굴 등록</button>
		</div>
	</div>
</div>

<script type="text/javascript">
	const contextPath = '${pageContext.request.contextPath}';

	async function changeNickname() {
		const nickname = document.getElementById('new-nickname').value.trim();
		if (!nickname) { alert('닉네임을 입력해주세요.'); return; }

		const res = await fetch(contextPath + '/user/profile/nickname', {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ nickname: nickname })
		});
		const result = await res.json();
		alert(result.message);
		if (result.success) location.reload();
	}

	async function changePassword() {
		const current = document.getElementById('current-password').value;
		const newPw = document.getElementById('new-password').value;
		const newPw2 = document.getElementById('new-password2').value;

		if (!current || !newPw) { alert('비밀번호를 입력해주세요.'); return; }
		if (newPw !== newPw2) { alert('새 비밀번호가 일치하지 않습니다.'); return; }
		if (newPw.length < 4) { alert('비밀번호는 4자 이상이어야 합니다.'); return; }

		const res = await fetch(contextPath + '/user/profile/password', {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ currentPassword: current, newPassword: newPw })
		});
		const result = await res.json();
		alert(result.message);
		if (result.success) {
			document.getElementById('current-password').value = '';
			document.getElementById('new-password').value = '';
			document.getElementById('new-password2').value = '';
		}
	}

	// ===== 얼굴 로그인 등록 =====
	let faceVideo, faceCanvas, faceCameraStarted = false, faceCaptured = null;

	function faceStatus(text, type) {
		const el = document.getElementById('face-status');
		el.style.display = 'block';
		el.className = 'alert alert-' + (type === 'success' ? 'success' : (type === 'info' ? 'info' : 'error'));
		el.textContent = text;
	}

	function faceCapture() {
		faceCanvas.width = faceVideo.videoWidth;
		faceCanvas.height = faceVideo.videoHeight;
		faceCanvas.getContext('2d').drawImage(faceVideo, 0, 0);
		return faceCanvas.toDataURL('image/jpeg', 0.8).split(',')[1];
	}

	function faceSleep(ms) { return new Promise(function(r) { setTimeout(r, ms); }); }

	document.getElementById('face-start-btn').addEventListener('click', async function() {
		faceVideo = document.getElementById('webcam');
		faceCanvas = document.getElementById('canvas');
		document.getElementById('face-cam-area').style.display = 'block';
		this.style.display = 'none';
		try {
			const stream = await navigator.mediaDevices.getUserMedia({ video: { width: 640, height: 480, facingMode: 'user' } });
			faceVideo.srcObject = stream;
			await faceVideo.play();
			faceCameraStarted = true;
			faceStatus('카메라 준비 완료! 캡처 버튼을 눌러 얼굴을 등록하세요.', 'success');
		} catch (err) {
			faceStatus('카메라 접근이 거부되었습니다. 카메라 권한을 허용해주세요.', 'error');
		}
	});

	document.getElementById('face-capture-btn').addEventListener('click', async function() {
		if (!faceCameraStarted) { faceStatus('먼저 카메라를 켜주세요.', 'error'); return; }
		const btn = this;
		btn.disabled = true;
		try {
			faceStatus('얼굴 확인 중...', 'info');
			const img = faceCapture();
			const res = await fetch(contextPath + '/user/check/face', {
				method: 'POST', headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ image: img })
			});
			const chk = await res.json();
			if (!chk.valid) {
				faceCaptured = null; btn.style.background = 'var(--danger)';
				faceStatus(chk.message || '얼굴이 감지되지 않았습니다.', 'error');
				btn.disabled = false; return;
			}

			btn.style.background = 'var(--gold)';
			const liveOk = await faceLiveness();
			if (!liveOk) {
				faceCaptured = null; btn.style.background = 'var(--danger)';
				faceStatus('라이브니스 확인 실패. 다시 시도해주세요.', 'error');
				btn.disabled = false; return;
			}

			let valid = null;
			for (let i = 0; i < 5; i++) {
				const im = faceCapture();
				const r = await fetch(contextPath + '/user/check/face', {
					method: 'POST', headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({ image: im })
				});
				if ((await r.json()).valid) { valid = im; break; }
				await faceSleep(400);
			}
			if (!valid) {
				faceCaptured = null; btn.style.background = 'var(--danger)';
				faceStatus('정면을 바라본 상태로 다시 시도해주세요.', 'error');
				btn.disabled = false; return;
			}

			faceCaptured = valid;
			btn.style.background = 'var(--success)';
			faceStatus('얼굴 캡처 완료! [얼굴 등록] 버튼을 눌러주세요.', 'success');
		} catch (e) {
			faceCaptured = null; btn.style.background = 'var(--danger)';
			faceStatus('Face API 서버 연결 실패. 서버가 실행 중인지 확인해주세요.', 'error');
		}
		btn.disabled = false;
	});

	async function faceLiveness() {
		faceStatus('정면을 바라봐주세요...', 'info');
		await faceSleep(600);
		const baseImg = faceCapture();
		const poseRes = await fetch(contextPath + '/user/pose', {
			method: 'POST', headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ image: baseImg })
		});
		const pose = await poseRes.json();
		if (!pose.success) { faceStatus(pose.message || '얼굴을 인식할 수 없습니다', 'error'); return false; }
		const baseline = pose.ratio;

		faceStatus('고개를 왼쪽으로 돌려주세요', 'info');
		if (!await facePoll(baseline, 'left', 6000)) { faceStatus('왼쪽 회전이 감지되지 않았습니다', 'error'); return false; }
		faceStatus('이제 오른쪽으로 돌려주세요', 'info');
		if (!await facePoll(baseline, 'right', 6000)) { faceStatus('오른쪽 회전이 감지되지 않았습니다', 'error'); return false; }
		faceStatus('다시 정면을 바라봐주세요...', 'info');
		await faceSleep(1000);
		return true;
	}

	function facePoll(baselineRatio, direction, timeoutMs) {
		return new Promise(function(resolve) {
			const start = Date.now();
			const timer = setInterval(async function() {
				if (Date.now() - start > timeoutMs) { clearInterval(timer); resolve(false); return; }
				try {
					const img = faceCapture();
					const res = await fetch(contextPath + '/user/check/turn', {
						method: 'POST', headers: { 'Content-Type': 'application/json' },
						body: JSON.stringify({ image: img, baselineRatio: baselineRatio, direction: direction })
					});
					if ((await res.json()).detected) { clearInterval(timer); resolve(true); }
				} catch (e) {}
			}, 300);
		});
	}

	document.getElementById('face-register-btn').addEventListener('click', async function() {
		if (!faceCaptured) { faceStatus('먼저 캡처 버튼을 눌러 얼굴을 캡처해주세요.', 'error'); return; }
		this.disabled = true; this.textContent = '등록 중...';
		try {
			const res = await fetch(contextPath + '/user/profile/face', {
				method: 'POST', headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ image: faceCaptured })
			});
			const result = await res.json();
			faceStatus(result.message, result.success ? 'success' : 'error');
			if (result.success) { setTimeout(function() { location.reload(); }, 1500); }
		} catch (e) {
			faceStatus('서버 오류가 발생했습니다.', 'error');
		}
		this.disabled = false; this.textContent = '얼굴 등록';
	});
</script>

<jsp:include page="/WEB-INF/jsp/common/footer.jsp" />
</body>
</html>
