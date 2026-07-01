package kr.ac.kopo.review.service;

import java.util.List;
import java.util.Map;

import kr.ac.kopo.review.vo.ReviewVO;

public interface ReviewService {

	List<ReviewVO> selectReviewsByMovie(int movieNo);
	void addReview(ReviewVO reviewVO);
	void removeReview(int reviewNo);
	void removeReviewsByMovie(int movieNo);
	ReviewVO selectReview(int reviewNo);
	List<ReviewVO> selectReviewsByUser(int userNo);
	boolean hasReviewed(int userNo, int movieNo);
	ReviewVO selectMyReview(int userNo, int movieNo);
	void editReview(ReviewVO reviewVO);
	List<ReviewVO> getAllReviews();
	void adminAddReview(ReviewVO reviewVO);
	void adminEditReview(ReviewVO reviewVO);
	Map<String, Object> toggleReaction(int reviewNo, int userNo, String reactionType);
}
