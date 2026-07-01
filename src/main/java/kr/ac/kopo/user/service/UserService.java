package kr.ac.kopo.user.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.HttpEntity;
import org.springframework.http.HttpHeaders;
import org.springframework.http.MediaType;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.bcrypt.BCryptPasswordEncoder;
import org.springframework.stereotype.Service;
import org.springframework.web.client.RestTemplate;

import kr.ac.kopo.user.dao.UserDAO;
import kr.ac.kopo.user.vo.UserVO;

@Service
public class UserService {

	@Autowired
	private UserDAO userDAO;

	private RestTemplate restTemplate = new RestTemplate();
	private BCryptPasswordEncoder passwordEncoder = new BCryptPasswordEncoder();

	private static final String FACE_API_URL = "http://localhost:8000";

	/**
	 * 얼굴 등록: Python API에 이미지를 보내서 face encoding을 받아온 후 DB에 저장
	 */
	public void registerFace(String username, String nickname, String imageBase64) {
		// 닉네임 중복 체크 (닉네임은 고유해야 함)
		UserVO existingNickname = userDAO.selectByNickname(nickname);
		if (existingNickname != null) {
			throw new RuntimeException("이미 사용 중인 닉네임입니다: " + nickname);
		}
		// 사용자명은 중복 허용 (같은 이름으로 여러 계정 가능)

		// Python 얼굴인식 API 호출 - 얼굴 encoding 추출
		Map<String, String> request = new HashMap<>();
		request.put("username", username);
		request.put("image", imageBase64);

		HttpHeaders headers = new HttpHeaders();
		headers.setContentType(MediaType.APPLICATION_JSON);
		HttpEntity<Map<String, String>> entity = new HttpEntity<>(request, headers);

		ResponseEntity<Map> response = restTemplate.postForEntity(
				FACE_API_URL + "/register", entity, Map.class);

		if (response.getBody() == null || !Boolean.TRUE.equals(response.getBody().get("success"))) {
			throw new RuntimeException("얼굴 등록 실패: 얼굴이 감지되지 않았습니다");
		}

		String encoding = (String) response.getBody().get("encoding");

		// 얼굴 중복 체크: 이미 등록된 얼굴인지 확인
		List<UserVO> existingUsers = userDAO.selectAllFaceUsers();
		for (UserVO user : existingUsers) {
			if (user.getFaceEncoding() == null) continue;

			Map<String, String> verifyReq = new HashMap<>();
			verifyReq.put("image", imageBase64);
			verifyReq.put("stored_encoding", user.getFaceEncoding());

			HttpHeaders verifyHeaders = new HttpHeaders();
			verifyHeaders.setContentType(MediaType.APPLICATION_JSON);
			HttpEntity<Map<String, String>> verifyEntity = new HttpEntity<>(verifyReq, verifyHeaders);

			try {
				ResponseEntity<Map> verifyRes = restTemplate.postForEntity(
						FACE_API_URL + "/verify", verifyEntity, Map.class);
				if (verifyRes.getBody() != null && Boolean.TRUE.equals(verifyRes.getBody().get("matched"))) {
					throw new RuntimeException("이미 등록된 얼굴입니다. (기존 계정: " + user.getUsername() + ")");
				}
			} catch (RuntimeException e) {
				throw e;
			} catch (Exception e) {
				System.out.println("얼굴 중복 체크 중 오류: " + e.getMessage());
			}
		}

		UserVO userVO = new UserVO();
		userVO.setUsername(username);
		userVO.setNickname(nickname);
		userVO.setFaceRegistered("Y");
		userVO.setFaceEncoding(encoding);
		userDAO.insertUser(userVO);
	}

	/**
	 * 얼굴 로그인: Python API에 이미지를 보내서 DB의 모든 사용자와 비교
	 */
	public UserVO verifyFace(String imageBase64) {
		List<UserVO> users = userDAO.selectAllFaceUsers();

		for (UserVO user : users) {
			if (user.getFaceEncoding() == null) continue;

			Map<String, String> request = new HashMap<>();
			request.put("image", imageBase64);
			request.put("stored_encoding", user.getFaceEncoding());

			HttpHeaders headers = new HttpHeaders();
			headers.setContentType(MediaType.APPLICATION_JSON);
			HttpEntity<Map<String, String>> entity = new HttpEntity<>(request, headers);

			try {
				ResponseEntity<Map> response = restTemplate.postForEntity(
						FACE_API_URL + "/verify", entity, Map.class);

				if (response.getBody() != null && Boolean.TRUE.equals(response.getBody().get("matched"))) {
					System.out.println("얼굴 매칭 성공: " + user.getUsername());
					return user;
				}
			} catch (Exception e) {
				System.out.println("얼굴 검증 실패: " + user.getUsername() + " - " + e.getMessage());
			}
		}

		System.out.println("얼굴 매칭 실패: 일치하는 사용자 없음");
		return null;
	}

	/**
	 * 이미지에서 얼굴 encoding을 추출하고, 다른 계정에 이미 등록된 얼굴인지 검사한다.
	 * excludeUserNo에 해당하는 계정은 중복 검사에서 제외(본인 재등록). 신규 가입은 0을 넘긴다.
	 */
	private String extractFaceEncoding(String username, String imageBase64, int excludeUserNo) {
		Map<String, String> request = new HashMap<>();
		request.put("username", username);
		request.put("image", imageBase64);

		HttpHeaders headers = new HttpHeaders();
		headers.setContentType(MediaType.APPLICATION_JSON);
		HttpEntity<Map<String, String>> entity = new HttpEntity<>(request, headers);

		ResponseEntity<Map> response = restTemplate.postForEntity(
				FACE_API_URL + "/register", entity, Map.class);

		if (response.getBody() == null || !Boolean.TRUE.equals(response.getBody().get("success"))) {
			throw new RuntimeException("얼굴 등록 실패: 얼굴이 감지되지 않았습니다");
		}

		String encoding = (String) response.getBody().get("encoding");

		// 다른 계정에 이미 등록된 얼굴인지 확인
		List<UserVO> existingUsers = userDAO.selectAllFaceUsers();
		for (UserVO user : existingUsers) {
			if (user.getFaceEncoding() == null || user.getNo() == excludeUserNo) continue;

			Map<String, String> verifyReq = new HashMap<>();
			verifyReq.put("image", imageBase64);
			verifyReq.put("stored_encoding", user.getFaceEncoding());

			HttpHeaders verifyHeaders = new HttpHeaders();
			verifyHeaders.setContentType(MediaType.APPLICATION_JSON);
			HttpEntity<Map<String, String>> verifyEntity = new HttpEntity<>(verifyReq, verifyHeaders);

			try {
				ResponseEntity<Map> verifyRes = restTemplate.postForEntity(
						FACE_API_URL + "/verify", verifyEntity, Map.class);
				if (verifyRes.getBody() != null && Boolean.TRUE.equals(verifyRes.getBody().get("matched"))) {
					throw new RuntimeException("이미 다른 계정(" + user.getUsername() + ")에 등록된 얼굴입니다.");
				}
			} catch (RuntimeException e) {
				throw e;
			} catch (Exception e) {
				System.out.println("얼굴 중복 체크 중 오류: " + e.getMessage());
			}
		}

		return encoding;
	}

	/**
	 * 로그인한 사용자가 자기 계정에 얼굴을 추가로 등록 (비밀번호 가입 → 얼굴 로그인도 가능하게)
	 */
	public void addFaceToUser(int userNo, String username, String imageBase64) {
		String encoding = extractFaceEncoding(username, imageBase64, userNo);
		UserVO update = new UserVO();
		update.setNo(userNo);
		update.setFaceEncoding(encoding);
		userDAO.updateFace(update);
	}

	/**
	 * 일반 회원가입 + (선택) 얼굴 동시 등록. image가 있으면 한 계정에 비밀번호와 얼굴을 모두 저장한다.
	 */
	public void registerWithPasswordAndFace(UserVO userVO, String imageBase64) {
		UserVO existingNickname = userDAO.selectByNickname(userVO.getNickname());
		if (existingNickname != null) {
			throw new RuntimeException("이미 사용 중인 닉네임입니다: " + userVO.getNickname());
		}

		String encoding = null;
		if (imageBase64 != null && !imageBase64.trim().isEmpty()) {
			encoding = extractFaceEncoding(userVO.getUsername(), imageBase64, 0);
		}

		userVO.setRole("USER");
		userVO.setPassword(passwordEncoder.encode(userVO.getPassword()));
		if (encoding != null) {
			userVO.setFaceRegistered("Y");
			userVO.setFaceEncoding(encoding);
		} else {
			userVO.setFaceRegistered("N");
		}
		userDAO.insertUser(userVO);
	}

	public void registerWithPassword(UserVO userVO) {
		UserVO existingNickname = userDAO.selectByNickname(userVO.getNickname());
		if (existingNickname != null) {
			throw new RuntimeException("이미 사용 중인 닉네임입니다: " + userVO.getNickname());
		}
		userVO.setFaceRegistered("N");
		userVO.setRole("USER");
		userVO.setPassword(passwordEncoder.encode(userVO.getPassword()));
		userDAO.insertUser(userVO);
	}

	public UserVO loginByPassword(String username, String password) {
		UserVO user = userDAO.selectByUsername(username);
		if (user == null || user.getPassword() == null) return null;
		String dbPassword = user.getPassword();
		boolean isBcrypt = dbPassword.startsWith("$2a$") || dbPassword.startsWith("$2b$") || dbPassword.startsWith("$2y$");
		if (isBcrypt) {
			if (passwordEncoder.matches(password, dbPassword)) return user;
		} else {
			if (password.equals(dbPassword)) return user;
		}
		return null;
	}

	public UserVO selectByUsername(String username) {
		return userDAO.selectByUsername(username);
	}

	public List<UserVO> selectAll() {
		return userDAO.selectAll();
	}

	public void deleteUser(int no) {
		userDAO.deleteByNo(no);
	}

	public void updateNickname(int userNo, String nickname) {
		UserVO user = new UserVO();
		user.setNo(userNo);
		user.setNickname(nickname);
		userDAO.updateNickname(user);
	}

	public void updatePassword(int userNo, String oldPassword, String newPassword) {
		UserVO user = userDAO.selectByNo(userNo);
		if (user == null) throw new RuntimeException("사용자를 찾을 수 없습니다");
		boolean match = false;
		if (user.getPassword() != null) {
			String dbPassword = user.getPassword();
			boolean isBcrypt = dbPassword.startsWith("$2a$") || dbPassword.startsWith("$2b$") || dbPassword.startsWith("$2y$");
			if (isBcrypt) {
				match = passwordEncoder.matches(oldPassword, dbPassword);
			} else {
				match = oldPassword.equals(dbPassword);
			}
		}
		if (!match) throw new RuntimeException("현재 비밀번호가 올바르지 않습니다");
		UserVO update = new UserVO();
		update.setNo(userNo);
		update.setPassword(passwordEncoder.encode(newPassword));
		userDAO.updatePassword(update);
	}

	/**
	 * 얼굴 사전 체크: Python API /check 호출하여 얼굴 감지 상태 확인
	 */
	public Map<String, Object> checkFace(String imageBase64) {
		Map<String, Object> result = new HashMap<>();

		try {
			Map<String, String> request = new HashMap<>();
			request.put("image", imageBase64);

			HttpHeaders headers = new HttpHeaders();
			headers.setContentType(MediaType.APPLICATION_JSON);
			HttpEntity<Map<String, String>> entity = new HttpEntity<>(request, headers);

			ResponseEntity<Map> response = restTemplate.postForEntity(
					FACE_API_URL + "/check", entity, Map.class);

			if (response.getBody() != null) {
				result.putAll(response.getBody());
			}
		} catch (Exception e) {
			result.put("valid", false);
			result.put("message", "Face API 연결 실패. 서버가 실행 중인지 확인해주세요.");
		}

		return result;
	}

	/**
	 * 라이브니스 체크 1단계: 정면 기준 코 위치 비율(baseline) 조회
	 */
	public Map<String, Object> getPose(String imageBase64) {
		Map<String, Object> result = new HashMap<>();

		try {
			Map<String, String> request = new HashMap<>();
			request.put("image", imageBase64);

			HttpHeaders headers = new HttpHeaders();
			headers.setContentType(MediaType.APPLICATION_JSON);
			HttpEntity<Map<String, String>> entity = new HttpEntity<>(request, headers);

			ResponseEntity<Map> response = restTemplate.postForEntity(
					FACE_API_URL + "/pose", entity, Map.class);

			if (response.getBody() != null) {
				result.putAll(response.getBody());
			}
		} catch (Exception e) {
			result.put("success", false);
			result.put("message", "Face API 연결 실패. 서버가 실행 중인지 확인해주세요.");
		}

		return result;
	}

	/**
	 * 라이브니스 체크 2단계: 현재 프레임이 baseline 대비 지정 방향으로 충분히 돌아갔는지 확인
	 */
	public Map<String, Object> checkTurn(String imageBase64, double baselineRatio, String direction) {
		Map<String, Object> result = new HashMap<>();

		try {
			Map<String, Object> request = new HashMap<>();
			request.put("image", imageBase64);
			request.put("baseline_ratio", baselineRatio);
			request.put("direction", direction);

			HttpHeaders headers = new HttpHeaders();
			headers.setContentType(MediaType.APPLICATION_JSON);
			HttpEntity<Map<String, Object>> entity = new HttpEntity<>(request, headers);

			ResponseEntity<Map> response = restTemplate.postForEntity(
					FACE_API_URL + "/check-turn", entity, Map.class);

			if (response.getBody() != null) {
				result.putAll(response.getBody());
			}
		} catch (Exception e) {
			result.put("detected", false);
		}

		return result;
	}
}
