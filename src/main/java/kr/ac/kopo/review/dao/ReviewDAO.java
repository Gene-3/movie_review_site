package kr.ac.kopo.review.dao;

import java.util.List;
import java.util.Map;

import kr.ac.kopo.review.vo.ReviewReactionVO;
import kr.ac.kopo.review.vo.ReviewVO;

public interface ReviewDAO {

	List<ReviewVO> selectListByMovie(int movieNo);
	void insertReview(ReviewVO reviewVO);
	void deleteReview(int reviewNo);
	void deleteByMovie(int movieNo);
	ReviewVO selectOne(int reviewNo);
	List<ReviewVO> selectListByUser(int userNo);
	ReviewVO selectByUserAndMovie(Map<String, Object> params);
	void updateReview(ReviewVO reviewVO);
	List<ReviewVO> selectAll();
	void insertAdminReview(ReviewVO reviewVO);

	ReviewReactionVO selectReaction(ReviewReactionVO vo);
	void insertReaction(ReviewReactionVO vo);
	void updateReaction(ReviewReactionVO vo);
	void deleteReaction(ReviewReactionVO vo);
	void refreshReactionCounts(int reviewNo);
}
