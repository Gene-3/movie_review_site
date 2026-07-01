package kr.ac.kopo.review.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import kr.ac.kopo.movie.service.MovieService;
import kr.ac.kopo.review.dao.ReviewDAO;
import kr.ac.kopo.review.vo.ReviewReactionVO;
import kr.ac.kopo.review.vo.ReviewVO;

@Service
public class ReviewServiceImpl implements ReviewService {

	@Autowired
	private ReviewDAO reviewDAO;

	@Autowired
	private MovieService movieService;

	@Override
	public List<ReviewVO> selectReviewsByMovie(int movieNo) {
		return reviewDAO.selectListByMovie(movieNo);
	}

	@Override
	public void addReview(ReviewVO reviewVO) {
		if (hasReviewed(reviewVO.getUserNo(), reviewVO.getMovieNo())) {
			throw new IllegalStateException("이미 이 영화에 리뷰를 작성하셨습니다");
		}
		reviewDAO.insertReview(reviewVO);
		movieService.updateMovieStats(reviewVO.getMovieNo());
	}

	@Override
	public void removeReview(int reviewNo) {
		ReviewVO review = reviewDAO.selectOne(reviewNo);
		reviewDAO.deleteReview(reviewNo);
		if (review != null) {
			movieService.updateMovieStats(review.getMovieNo());
		}
	}

	@Override
	public ReviewVO selectReview(int reviewNo) {
		return reviewDAO.selectOne(reviewNo);
	}

	@Override
	public List<ReviewVO> selectReviewsByUser(int userNo) {
		return reviewDAO.selectListByUser(userNo);
	}

	@Override
	public boolean hasReviewed(int userNo, int movieNo) {
		return selectMyReview(userNo, movieNo) != null;
	}

	@Override
	public ReviewVO selectMyReview(int userNo, int movieNo) {
		java.util.Map<String, Object> params = new java.util.HashMap<>();
		params.put("userNo", userNo);
		params.put("movieNo", movieNo);
		return reviewDAO.selectByUserAndMovie(params);
	}

	@Override
	public void editReview(ReviewVO reviewVO) {
		reviewDAO.updateReview(reviewVO);
		movieService.updateMovieStats(reviewVO.getMovieNo());
	}

	@Override
	public void removeReviewsByMovie(int movieNo) {
		reviewDAO.deleteByMovie(movieNo);
	}

	@Override
	public List<ReviewVO> getAllReviews() {
		return reviewDAO.selectAll();
	}

	@Override
	public void adminAddReview(ReviewVO reviewVO) {
		reviewDAO.insertAdminReview(reviewVO);
		movieService.updateMovieStats(reviewVO.getMovieNo());
	}

	@Override
	public void adminEditReview(ReviewVO reviewVO) {
		reviewDAO.updateReview(reviewVO);
		movieService.updateMovieStats(reviewVO.getMovieNo());
	}

	@Override
	public Map<String, Object> toggleReaction(int reviewNo, int userNo, String reactionType) {
		ReviewReactionVO vo = new ReviewReactionVO();
		vo.setReviewNo(reviewNo);
		vo.setUserNo(userNo);

		ReviewReactionVO existing = reviewDAO.selectReaction(vo);
		if (existing != null) {
			if (existing.getReactionType().equals(reactionType)) {
				reviewDAO.deleteReaction(vo);
			} else {
				vo.setReactionType(reactionType);
				reviewDAO.updateReaction(vo);
			}
		} else {
			vo.setReactionType(reactionType);
			reviewDAO.insertReaction(vo);
		}

		reviewDAO.refreshReactionCounts(reviewNo);
		ReviewVO review = reviewDAO.selectOne(reviewNo);
		Map<String, Object> result = new HashMap<>();
		result.put("likeCount", review != null ? review.getLikeCount() : 0);
		result.put("dislikeCount", review != null ? review.getDislikeCount() : 0);
		return result;
	}
}
