package kr.ac.kopo.user.controller;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.ResponseBody;

import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.notification.service.NotificationService;
import kr.ac.kopo.notification.vo.NotificationVO;
import kr.ac.kopo.review.service.ReviewService;
import kr.ac.kopo.user.service.UserService;
import kr.ac.kopo.user.vo.UserVO;

@Controller
public class UserController {

	@Autowired
	private UserService userService;

	@Autowired
	private NotificationService notificationService;

	@Autowired
	private ReviewService reviewService;

	@GetMapping("/user/login")
	public String loginPage() {
		return "user/login";
	}

	@GetMapping("/user/register")
	public String registerPage() {
		return "user/register";
	}

	// 통합 로그인 — type: "password" | "face"
	@PostMapping("/user/login")
	@ResponseBody
	public Map<String, Object> login(@RequestBody Map<String, String> request, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		String type = request.getOrDefault("type", "password");
		try {
			UserVO user = null;
			if ("face".equals(type)) {
				String image = request.get("image");
				user = userService.verifyFace(image);
				if (user == null) {
					result.put("success", false);
					result.put("message", "얼굴을 인식할 수 없습니다. 먼저 회원가입해주세요.");
					return result;
				}
			} else {
				String username = request.get("username");
				String password = request.get("password");
				user = userService.loginByPassword(username, password);
				if (user == null) {
					result.put("success", false);
					result.put("message", "아이디 또는 비밀번호가 올바르지 않습니다.");
					return result;
				}
			}
			session.setAttribute("loginUser", user);
			result.put("success", true);
			result.put("nickname", user.getNickname());
			result.put("isAdmin", user.isAdmin());
		} catch (Exception e) {
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	// 통합 회원가입 — type: "password" | "face"
	@PostMapping("/user/register")
	@ResponseBody
	public Map<String, Object> register(@RequestBody Map<String, String> request, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		try {
			String username = request.get("username");
			String nickname = request.get("nickname");
			if (userService.selectByUsername(username) != null) {
				result.put("success", false);
				result.put("message", "이미 사용 중인 아이디입니다.");
				return result;
			}
			// 회원가입은 항상 아이디+비밀번호 기반, 얼굴은 선택적으로 함께 등록
			String password = request.get("password");
			String image = request.get("image"); // 선택: 함께 등록할 얼굴 이미지
			UserVO userVO = new UserVO();
			userVO.setUsername(username);
			userVO.setNickname(nickname);
			userVO.setPassword(password);
			userService.registerWithPasswordAndFace(userVO, image);

			UserVO savedUser = userService.selectByUsername(username);
			session.setAttribute("loginUser", savedUser);
			result.put("success", true);
			result.put("message", "회원가입 성공!");
		} catch (Exception e) {
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	// 얼굴 체크 (기존 유지)
	@PostMapping("/user/check/face")
	@ResponseBody
	public Map<String, Object> checkFace(@RequestBody Map<String, String> request) {
		return userService.checkFace(request.get("image"));
	}

	@PostMapping("/user/pose")
	@ResponseBody
	public Map<String, Object> getPose(@RequestBody Map<String, String> request) {
		return userService.getPose(request.get("image"));
	}

	@PostMapping("/user/check/turn")
	@ResponseBody
	public Map<String, Object> checkTurn(@RequestBody Map<String, Object> request) {
		String image = (String) request.get("image");
		double baselineRatio = ((Number) request.get("baselineRatio")).doubleValue();
		String direction = (String) request.get("direction");
		return userService.checkTurn(image, baselineRatio, direction);
	}

	// 프로필 페이지
	@GetMapping("/user/profile")
	public String profilePage(HttpSession session, Model model) {
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) return "redirect:/user/login";
		model.addAttribute("myReviews", reviewService.selectReviewsByUser(loginUser.getNo()));
		return "user/profile";
	}

	// 닉네임 변경
	@PostMapping("/user/profile/nickname")
	@ResponseBody
	public Map<String, Object> changeNickname(@RequestBody Map<String, String> request, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) { result.put("success", false); return result; }
		String newNickname = request.get("nickname");
		if (newNickname == null || newNickname.trim().isEmpty()) {
			result.put("success", false);
			result.put("message", "닉네임을 입력해주세요");
			return result;
		}
		try {
			userService.updateNickname(loginUser.getNo(), newNickname.trim());
			loginUser.setNickname(newNickname.trim());
			session.setAttribute("loginUser", loginUser);
			result.put("success", true);
			result.put("message", "닉네임이 변경되었습니다");
		} catch (Exception e) {
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	// 비밀번호 변경
	@PostMapping("/user/profile/password")
	@ResponseBody
	public Map<String, Object> changePassword(@RequestBody Map<String, String> request, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) { result.put("success", false); return result; }
		try {
			String oldPw = request.get("currentPassword") != null ? request.get("currentPassword") : request.get("oldPassword");
			userService.updatePassword(loginUser.getNo(), oldPw, request.get("newPassword"));
			result.put("success", true);
			result.put("message", "비밀번호가 변경되었습니다");
		} catch (Exception e) {
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	// 로그인 후 얼굴 등록 (기존 계정에 얼굴 로그인 추가)
	@PostMapping("/user/profile/face")
	@ResponseBody
	public Map<String, Object> registerFaceForLoggedInUser(@RequestBody Map<String, String> request, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) {
			result.put("success", false);
			result.put("message", "로그인이 필요합니다");
			return result;
		}
		try {
			userService.addFaceToUser(loginUser.getNo(), loginUser.getUsername(), request.get("image"));
			loginUser.setFaceRegistered("Y");
			session.setAttribute("loginUser", loginUser);
			result.put("success", true);
			result.put("message", "얼굴이 등록되었습니다. 이제 얼굴로도 로그인할 수 있습니다.");
		} catch (Exception e) {
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	@GetMapping("/user/logout")
	public String logout(HttpSession session) {
		session.invalidate();
		return "redirect:/movie";
	}

	// 알림 API — JSP에서 리스트를 직접 배열로 받도록 반환
	@GetMapping("/user/notifications")
	@ResponseBody
	public List<NotificationVO> getNotifications(HttpSession session) {
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) return List.of();
		return notificationService.getByUser(loginUser.getNo());
	}

	@PostMapping("/user/notifications/{no}/read")
	@ResponseBody
	public Map<String, Object> markNotificationRead(@PathVariable("no") int no, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		notificationService.markRead(no);
		result.put("success", true);
		return result;
	}

	@PostMapping("/user/notifications/readAll")
	@ResponseBody
	public Map<String, Object> markAllNotificationsRead(HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) { result.put("success", false); return result; }
		notificationService.markAllRead(loginUser.getNo());
		result.put("success", true);
		return result;
	}

	@GetMapping("/user/notifications/count")
	@ResponseBody
	public Map<String, Object> getUnreadCount(HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) { result.put("count", 0); return result; }
		result.put("count", notificationService.countUnread(loginUser.getNo()));
		return result;
	}
}
