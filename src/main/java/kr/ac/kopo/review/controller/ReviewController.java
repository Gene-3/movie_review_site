package kr.ac.kopo.review.controller;

import java.util.HashMap;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.DeleteMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RestController;

import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.report.service.ReportService;
import kr.ac.kopo.report.vo.ReportVO;
import kr.ac.kopo.review.service.ReviewService;
import kr.ac.kopo.review.vo.ReviewVO;
import kr.ac.kopo.user.vo.UserVO;

@RestController
public class ReviewController {

	@Autowired
	private ReviewService reviewService;

	@Autowired
	private ReportService reportService;

	@PostMapping("/review/{movieNo}")
	public Map<String, Object> addReview(@PathVariable("movieNo") int movieNo,
			@RequestBody ReviewVO reviewVO, HttpSession session) {

		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) {
			result.put("success", false);
			result.put("message", "로그인이 필요합니다");
			return result;
		}
		reviewVO.setMovieNo(movieNo);
		reviewVO.setUserNo(loginUser.getNo());
		try {
			reviewService.addReview(reviewVO);
			result.put("success", true);
			result.put("message", "리뷰가 등록되었습니다");
		} catch (IllegalStateException e) {
			result.put("success", false);
			result.put("message", e.getMessage());
		}
		return result;
	}

	@PutMapping("/review/{reviewNo}")
	public Map<String, Object> updateReview(@PathVariable("reviewNo") int reviewNo,
			@RequestBody ReviewVO reviewVO, HttpSession session) {

		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) {
			result.put("success", false);
			result.put("message", "로그인이 필요합니다");
			return result;
		}
		ReviewVO existing = reviewService.selectReview(reviewNo);
		if (existing == null || existing.getUserNo() != loginUser.getNo()) {
			result.put("success", false);
			result.put("message", "수정 권한이 없습니다");
			return result;
		}
		reviewVO.setNo(reviewNo);
		reviewVO.setMovieNo(existing.getMovieNo());
		reviewVO.setUserNo(loginUser.getNo());
		reviewService.editReview(reviewVO);
		result.put("success", true);
		result.put("message", "리뷰가 수정되었습니다");
		return result;
	}

	@DeleteMapping("/review/{reviewNo}")
	public Map<String, Object> deleteReview(@PathVariable("reviewNo") int reviewNo, HttpSession session) {

		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) {
			result.put("success", false);
			result.put("message", "로그인이 필요합니다");
			return result;
		}
		ReviewVO review = reviewService.selectReview(reviewNo);
		if (review != null && review.getUserNo() == loginUser.getNo()) {
			reviewService.removeReview(reviewNo);
			result.put("success", true);
			result.put("message", "리뷰가 삭제되었습니다");
		} else {
			result.put("success", false);
			result.put("message", "삭제 권한이 없습니다");
		}
		return result;
	}

	// 좋아요/싫어요 토글
	@PostMapping("/review/{reviewNo}/reaction")
	public Map<String, Object> toggleReaction(@PathVariable("reviewNo") int reviewNo,
			@RequestBody Map<String, String> request, HttpSession session) {

		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) {
			result.put("success", false);
			result.put("message", "로그인이 필요합니다");
			return result;
		}
		String type = request.get("type");
		if (!"LIKE".equals(type) && !"DISLIKE".equals(type)) {
			result.put("success", false);
			result.put("message", "잘못된 요청입니다");
			return result;
		}
		Map<String, Object> reactionResult = reviewService.toggleReaction(reviewNo, loginUser.getNo(), type);
		result.put("success", true);
		result.putAll(reactionResult);
		return result;
	}

	// 리뷰 신고
	@PostMapping("/review/{reviewNo}/report")
	public Map<String, Object> reportReview(@PathVariable("reviewNo") int reviewNo,
			@RequestBody Map<String, String> request, HttpSession session) {

		Map<String, Object> result = new HashMap<>();
		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) {
			result.put("success", false);
			result.put("message", "로그인이 필요합니다");
			return result;
		}
		String reason = request.get("reason");
		if (reason == null || reason.trim().isEmpty()) {
			result.put("success", false);
			result.put("message", "신고 사유를 입력해주세요");
			return result;
		}
		ReportVO reportVO = new ReportVO();
		reportVO.setReviewNo(reviewNo);
		reportVO.setReporterNo(loginUser.getNo());
		reportVO.setReason(reason);
		reportService.addReport(reportVO);
		result.put("success", true);
		result.put("message", "신고가 접수되었습니다");
		return result;
	}
}
