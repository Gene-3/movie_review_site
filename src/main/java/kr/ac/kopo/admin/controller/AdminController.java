package kr.ac.kopo.admin.controller;

import java.util.HashMap;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.ResponseBody;

import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.movie.service.MovieService;
import kr.ac.kopo.movie.vo.MovieVO;
import kr.ac.kopo.notification.service.NotificationService;
import kr.ac.kopo.notification.vo.NotificationVO;
import kr.ac.kopo.report.service.ReportService;
import kr.ac.kopo.report.vo.ReportVO;
import kr.ac.kopo.review.service.ReviewService;
import kr.ac.kopo.review.vo.ReviewVO;
import kr.ac.kopo.user.service.UserService;
import kr.ac.kopo.user.vo.UserVO;

@Controller
@RequestMapping("/admin")
public class AdminController {

	@Autowired
	private UserService userService;

	@Autowired
	private MovieService movieService;

	@Autowired
	private ReviewService reviewService;

	@Autowired
	private ReportService reportService;

	@Autowired
	private NotificationService notificationService;

	private boolean isAdmin(HttpSession session) {
		UserVO user = (UserVO) session.getAttribute("loginUser");
		return user != null && user.isAdmin();
	}

	@GetMapping("")
	public String dashboard(HttpSession session, Model model) {
		if (!isAdmin(session)) {
			return "redirect:/movie";
		}

		model.addAttribute("pendingReports", reportService.countPending());
		model.addAttribute("userCount", userService.selectAll().size());
		model.addAttribute("movieCount", movieService.selectAllMovie().size());
		model.addAttribute("reviewCount", reviewService.getAllReviews().size());

		return "admin/dashboard";
	}

	@GetMapping("/users")
	public String userList(HttpSession session, Model model) {
		if (!isAdmin(session)) {
			return "redirect:/movie";
		}
		model.addAttribute("userList", userService.selectAll());
		return "admin/users";
	}

	@DeleteMapping("/users/{no}")
	@ResponseBody
	public Map<String, Object> deleteUser(@PathVariable("no") int no, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		if (!isAdmin(session)) {
			result.put("success", false);
			result.put("message", "권한이 없습니다");
			return result;
		}
		userService.deleteUser(no);
		result.put("success", true);
		result.put("message", "회원이 삭제되었습니다");
		return result;
	}

	@GetMapping("/movies")
	public String movieList(HttpSession session, Model model) {
		if (!isAdmin(session)) {
			return "redirect:/movie";
		}
		model.addAttribute("movieList", movieService.selectAllMovie());
		return "admin/movies";
	}

	@PostMapping("/movies")
	@ResponseBody
	public Map<String, Object> addMovie(@RequestBody MovieVO movieVO, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		if (!isAdmin(session)) {
			result.put("success", false);
			result.put("message", "권한이 없습니다");
			return result;
		}
		movieService.addMovie(movieVO);
		result.put("success", true);
		result.put("message", "영화가 추가되었습니다");
		return result;
	}

	@PutMapping("/movies/{no}")
	@ResponseBody
	public Map<String, Object> updateMovie(@PathVariable("no") int no, @RequestBody MovieVO movieVO,
			HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		if (!isAdmin(session)) {
			result.put("success", false);
			result.put("message", "권한이 없습니다");
			return result;
		}
		movieVO.setNo(no);
		movieService.updateMovie(movieVO);
		result.put("success", true);
		result.put("message", "영화가 수정되었습니다");
		return result;
	}

	@DeleteMapping("/movies/{no}")
	@ResponseBody
	public Map<String, Object> deleteMovie(@PathVariable("no") int no, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		if (!isAdmin(session)) {
			result.put("success", false);
			result.put("message", "권한이 없습니다");
			return result;
		}
		reviewService.removeReviewsByMovie(no);
		movieService.deleteMovie(no);
		result.put("success", true);
		result.put("message", "영화가 삭제되었습니다");
		return result;
	}

	@GetMapping("/reviews")
	public String reviewList(HttpSession session, Model model) {
		if (!isAdmin(session)) {
			return "redirect:/movie";
		}
		model.addAttribute("reviewList", reviewService.getAllReviews());
		return "admin/reviews";
	}

	@PostMapping("/reviews")
	@ResponseBody
	public Map<String, Object> addReview(@RequestBody ReviewVO reviewVO, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		if (!isAdmin(session)) {
			result.put("success", false);
			result.put("message", "권한이 없습니다");
			return result;
		}
		if (reviewVO.getUserNo() == 0) reviewVO.setUserNo(0);
		reviewService.adminAddReview(reviewVO);
		result.put("success", true);
		result.put("message", "리뷰가 추가되었습니다");
		return result;
	}

	@PutMapping("/reviews/{reviewNo}")
	@ResponseBody
	public Map<String, Object> updateReview(@PathVariable("reviewNo") int reviewNo,
			@RequestBody ReviewVO reviewVO, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		if (!isAdmin(session)) {
			result.put("success", false);
			result.put("message", "권한이 없습니다");
			return result;
		}
		ReviewVO existing = reviewService.selectReview(reviewNo);
		if (existing == null) {
			result.put("success", false);
			result.put("message", "리뷰를 찾을 수 없습니다");
			return result;
		}
		reviewVO.setNo(reviewNo);
		reviewVO.setMovieNo(existing.getMovieNo());
		reviewService.adminEditReview(reviewVO);
		result.put("success", true);
		result.put("message", "리뷰가 수정되었습니다");
		return result;
	}

	@DeleteMapping("/reviews/{reviewNo}")
	@ResponseBody
	public Map<String, Object> deleteReview(@PathVariable("reviewNo") int reviewNo,
			@RequestParam(value = "movieNo", required = false, defaultValue = "0") int movieNo,
			HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		if (!isAdmin(session)) {
			result.put("success", false);
			result.put("message", "권한이 없습니다");
			return result;
		}

		ReviewVO review = reviewService.selectReview(reviewNo);
		if (review != null && movieNo == 0) {
			movieNo = review.getMovieNo();
		}

		reportService.deleteReportsByReviewNo(reviewNo);
		reviewService.removeReview(reviewNo);

		result.put("success", true);
		result.put("message", "리뷰가 삭제되었습니다");
		return result;
	}

	@GetMapping("/reports")
	public String reportList(HttpSession session, Model model) {
		if (!isAdmin(session)) {
			return "redirect:/movie";
		}
		model.addAttribute("reportList", reportService.getAllReports());
		return "admin/reports";
	}

	@PostMapping("/reports/{no}")
	@ResponseBody
	public Map<String, Object> handleReport(@PathVariable("no") int no,
			@RequestBody Map<String, Object> body, HttpSession session) {
		Map<String, Object> result = new HashMap<>();
		if (!isAdmin(session)) {
			result.put("success", false);
			result.put("message", "권한이 없습니다");
			return result;
		}

		String action = (String) body.get("action");
		String reason = (String) body.get("reason");
		int reviewNo = 0;
		if (body.get("reviewNo") != null) {
			reviewNo = ((Number) body.get("reviewNo")).intValue();
		}

		if ("RESOLVED".equals(action)) {
			ReviewVO review = reviewService.selectReview(reviewNo);
			int reviewUserNo = 0;
			if (review != null) {
				reviewUserNo = review.getUserNo();
			}

			reportService.deleteReportsByReviewNo(reviewNo);
			reviewService.removeReview(reviewNo);
			reportService.resolveReport(no);

			if (reviewUserNo > 0 && reason != null && !reason.trim().isEmpty()) {
				NotificationVO notif = new NotificationVO();
				notif.setUserNo(reviewUserNo);
				notif.setMessage("회원님의 리뷰가 관리자에 의해 삭제되었습니다. 사유: " + reason);
				notif.setReviewNo(reviewNo);
				notificationService.sendNotification(reviewUserNo,
						"회원님의 리뷰가 관리자에 의해 삭제되었습니다. 사유: " + reason, reviewNo);
			}

			result.put("success", true);
			result.put("message", "신고가 처리되었습니다. 리뷰가 삭제되었습니다.");
		} else if ("DISMISSED".equals(action)) {
			reportService.dismissReport(no);
			result.put("success", true);
			result.put("message", "신고가 기각되었습니다.");
		} else {
			result.put("success", false);
			result.put("message", "잘못된 요청입니다");
		}

		return result;
	}

}
