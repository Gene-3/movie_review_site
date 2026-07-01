<%@ page language="java" contentType="text/html; charset=UTF-8"
    pageEncoding="UTF-8"%>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<!DOCTYPE html>
<html>
<head>
<meta charset="UTF-8">
<title>로그인 - MovieReview</title>
<link rel="stylesheet" href="${pageContext.request.contextPath}/resources/css/style.css">
</head>
<body>

	<header class="navbar">
		<a href="${pageContext.request.contextPath}/movie" class="logo">Movie<span>Review</span></a>
		<nav>
			<a href="${pageContext.request.contextPath}/movie">Home</a>
			<a href="${pageContext.request.contextPath}/user/register" class="btn btn-outline btn-sm">회원가입</a>
		</nav>
	</header>

	<div class="container">
		<div class="auth-container">
			<h2>로그인</h2>
			<p class="subtitle">로그인 방식을 선택하세요</p>

			<div class="auth-tabs">
				<button class="auth-tab active" onclick="switchTab('password')">일반 로그인</button>
				<button class="auth-tab" onclick="switchTab('face')">얼굴 로그인</button>
			</div>

			<%-- 일반 로그인 탭 --%>
			<div id="tab-password" class="tab-content active">
				<div class="form-group">
					<label for="login-username">아이디</label>
					<input type="text" id="login-username" placeholder="아이디를 입력하세요" class="form-input">
				</div>
				<div class="form-group">
					<label for="login-password">비밀번호</label>
					<input type="password" id="login-password" placeholder="비밀번호를 입력하세요" class="form-input">
				</div>
				<button id="pw-login-btn" class="btn btn-primary" style="width:100%; padding:0.8rem; font-size:1.1rem; margin-top:0.5rem;">
					로그인
				</button>
			</div>

			<%-- 얼굴 로그인 탭 --%>
			<div id="tab-face" class="tab-content">
				<p id="camera-status" class="alert alert-info">카메라 시작 중...</p>

				<div class="webcam-container">
					<video id="webcam" autoplay playsinline></video>
					<canvas id="canvas" style="display:none;"></canvas>
				</div>

				<button id="login-btn" class="btn btn-primary" style="width:100%; padding:0.8rem; font-size:1.1rem; margin-top:1rem;">
					얼굴로 로그인
				</button>
			</div>

			<p style="text-align:center; margin-top:1.5rem; color:#868e96; font-size:0.85rem;">
				계정이 없으신가요?
				<a href="${pageContext.request.contextPath}/user/register" style="color:var(--accent);">회원가입</a>
			</p>
		</div>
	</div>

<script type="text/javascript">
	const contextPath = '${pageContext.request.contextPath}';
	let video, canvas;
	let cameraStarted = false;

	function switchTab(tab) {
		document.querySelectorAll('.auth-tab').forEach(function(t) { t.classList.remove('active'); });
		document.querySelectorAll('.tab-content').forEach(function(t) { t.classList.remove('active'); });
		document.getElementById('tab-' + tab).classList.add('active');
		event.target.classList.add('active');

		if (tab === 'face' && !cameraStarted) {
			startCamera();
		}
	}

	document.addEventListener("DOMContentLoaded", function() {
		video = document.getElementById('webcam');
		canvas = document.getElementById('canvas');

		// 일반 로그인
		document.getElementById('pw-login-btn').addEventListener('click', async function() {
			const username = document.getElementById('login-username').value.trim();
			const password = document.getElementById('login-password').value;

			if (!username || !password) {
				showMessage('아이디와 비밀번호를 입력해주세요.', 'error');
				return;
			}

			this.disabled = true;
			this.textContent = '로그인 중...';

			try {
				const response = await fetch(contextPath + '/user/login', {
					method: 'POST',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({ type: 'password', username: username, password: password })
				});
				const result = await response.json();

				if (result.success) {
					showMessage('환영합니다, ' + result.nickname + '님!', 'success');
					setTimeout(function() { location.href = result.isAdmin ? contextPath + '/admin' : contextPath + '/movie'; }, 1000);
				} else {
					showMessage(result.message || '로그인 실패', 'error');
					this.disabled = false;
					this.textContent = '로그인';
				}
			} catch (e) {
				showMessage('서버 오류가 발생했습니다.', 'error');
				this.disabled = false;
				this.textContent = '로그인';
			}
		});

		// Enter 키로 로그인
		document.getElementById('login-password').addEventListener('keydown', function(e) {
			if (e.key === 'Enter') document.getElementById('pw-login-btn').click();
		});

		// 얼굴 로그인
		document.getElementById('login-btn').addEventListener('click', async function() {
			const btn = this;
			btn.disabled = true;

			try {
				btn.textContent = '얼굴 확인 중...';
				const imageBase64 = captureImage();
				const checkRes = await fetch(contextPath + '/user/check/face', {
					method: 'POST',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({ image: imageBase64 })
				});
				const checkResult = await checkRes.json();

				if (!checkResult.valid) {
					showMessage(checkResult.message || '얼굴 감지 실패', 'error');
					resetButton(btn);
					return;
				}

				const liveOk = await runLivenessCheck(function(msg) {
					btn.textContent = msg;
					showMessage(msg, 'info');
				});

				if (!liveOk) {
					showMessage('라이브니스 확인에 실패했습니다. 다시 시도해주세요.', 'error');
					resetButton(btn);
					return;
				}

				btn.textContent = '얼굴 재확인 중...';
				const finalImage = await captureValidFace(5);
				if (!finalImage) {
					showMessage('얼굴이 인식되지 않았습니다. 정면을 바라본 상태로 다시 시도해주세요.', 'error');
					resetButton(btn);
					return;
				}

				showMessage('확인되었습니다!', 'success');

				btn.textContent = '로그인 중...';
				const response = await fetch(contextPath + '/user/login', {
					method: 'POST',
					headers: { 'Content-Type': 'application/json' },
					body: JSON.stringify({ type: 'face', image: finalImage })
				});
				const result = await response.json();

				if (result.success) {
					showMessage('환영합니다, ' + result.nickname + '님!', 'success');
					setTimeout(function() { location.href = result.isAdmin ? contextPath + '/admin' : contextPath + '/movie'; }, 1500);
				} else {
					showMessage(result.message || '얼굴 인식 실패', 'error');
					resetButton(btn);
				}
			} catch (e) {
				showMessage('서버 오류가 발생했습니다. Face API가 실행 중인지 확인해주세요.', 'error');
				resetButton(btn);
			}
		});
	});

	async function startCamera() {
		const statusEl = document.getElementById('camera-status');
		try {
			const stream = await navigator.mediaDevices.getUserMedia({
				video: { width: 640, height: 480, facingMode: 'user' }
			});
			video.srcObject = stream;
			await video.play();
			statusEl.textContent = '카메라 준비 완료!';
			statusEl.className = 'alert alert-success';
			cameraStarted = true;
		} catch (err) {
			statusEl.textContent = '카메라 접근이 거부되었습니다. 카메라 권한을 허용해주세요.';
			statusEl.className = 'alert alert-error';
		}
	}

	function resetButton(btn) {
		btn.disabled = false;
		btn.textContent = '얼굴로 로그인';
	}

	function captureImage() {
		canvas.width = video.videoWidth;
		canvas.height = video.videoHeight;
		canvas.getContext('2d').drawImage(video, 0, 0);
		return canvas.toDataURL('image/jpeg', 0.8).split(',')[1];
	}

	async function runLivenessCheck(updateMessage) {
		updateMessage('정면을 바라봐주세요...');
		await sleep(600);

		const baselineImg = captureImage();
		const poseRes = await fetch(contextPath + '/user/pose', {
			method: 'POST',
			headers: { 'Content-Type': 'application/json' },
			body: JSON.stringify({ image: baselineImg })
		});
		const poseResult = await poseRes.json();
		if (!poseResult.success) {
			updateMessage(poseResult.message || '얼굴을 인식할 수 없습니다');
			return false;
		}
		const baseline = poseResult.ratio;

		updateMessage('고개를 왼쪽으로 돌려주세요');
		const leftOk = await pollDirection(baseline, 'left', 6000);
		if (!leftOk) {
			updateMessage('왼쪽 회전이 감지되지 않았습니다');
			return false;
		}

		updateMessage('이제 오른쪽으로 돌려주세요');
		const rightOk = await pollDirection(baseline, 'right', 6000);
		if (!rightOk) {
			updateMessage('오른쪽 회전이 감지되지 않았습니다');
			return false;
		}

		updateMessage('다시 정면을 바라봐주세요...');
		await sleep(1000);

		return true;
	}

	async function captureValidFace(maxAttempts) {
		for (let i = 0; i < maxAttempts; i++) {
			const img = captureImage();
			const checkRes = await fetch(contextPath + '/user/check/face', {
				method: 'POST',
				headers: { 'Content-Type': 'application/json' },
				body: JSON.stringify({ image: img })
			});
			const checkResult = await checkRes.json();
			if (checkResult.valid) {
				return img;
			}
			await sleep(400);
		}
		return null;
	}

	function pollDirection(baselineRatio, direction, timeoutMs) {
		return new Promise(function(resolve) {
			const start = Date.now();
			const timer = setInterval(async function() {
				if (Date.now() - start > timeoutMs) {
					clearInterval(timer);
					resolve(false);
					return;
				}
				try {
					const img = captureImage();
					const res = await fetch(contextPath + '/user/check/turn', {
						method: 'POST',
						headers: { 'Content-Type': 'application/json' },
						body: JSON.stringify({ image: img, baselineRatio: baselineRatio, direction: direction })
					});
					const result = await res.json();
					if (result.detected) {
						clearInterval(timer);
						resolve(true);
					}
				} catch (e) {}
			}, 300);
		});
	}

	function sleep(ms) {
		return new Promise(function(resolve) { setTimeout(resolve, ms); });
	}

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
