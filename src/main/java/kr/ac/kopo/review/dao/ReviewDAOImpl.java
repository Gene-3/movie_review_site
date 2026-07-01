package kr.ac.kopo.review.dao;

import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import kr.ac.kopo.review.vo.ReviewReactionVO;
import kr.ac.kopo.review.vo.ReviewVO;

@Repository
public class ReviewDAOImpl implements ReviewDAO {

	@Autowired
	private SqlSessionTemplate sqlSession;

	@Override
	public List<ReviewVO> selectListByMovie(int movieNo) {
		return sqlSession.selectList("review.dao.ReviewDAO.selectListByMovie", movieNo);
	}

	@Override
	public void insertReview(ReviewVO reviewVO) {
		sqlSession.insert("review.dao.ReviewDAO.insert", reviewVO);
	}

	@Override
	public void deleteReview(int reviewNo) {
		sqlSession.delete("review.dao.ReviewDAO.delete", reviewNo);
	}

	@Override
	public ReviewVO selectOne(int reviewNo) {
		return sqlSession.selectOne("review.dao.ReviewDAO.selectOne", reviewNo);
	}

	@Override
	public List<ReviewVO> selectListByUser(int userNo) {
		return sqlSession.selectList("review.dao.ReviewDAO.selectListByUser", userNo);
	}

	@Override
	public ReviewVO selectByUserAndMovie(java.util.Map<String, Object> params) {
		return sqlSession.selectOne("review.dao.ReviewDAO.selectByUserAndMovie", params);
	}

	@Override
	public void updateReview(ReviewVO reviewVO) {
		sqlSession.update("review.dao.ReviewDAO.update", reviewVO);
	}

	@Override
	public void deleteByMovie(int movieNo) {
		sqlSession.delete("review.dao.ReviewDAO.deleteByMovie", movieNo);
	}

	@Override
	public List<ReviewVO> selectAll() {
		return sqlSession.selectList("review.dao.ReviewDAO.selectAll");
	}

	@Override
	public void insertAdminReview(ReviewVO reviewVO) {
		sqlSession.insert("review.dao.ReviewDAO.insertAdminReview", reviewVO);
	}

	@Override
	public ReviewReactionVO selectReaction(ReviewReactionVO vo) {
		return sqlSession.selectOne("review.dao.ReviewDAO.selectReaction", vo);
	}

	@Override
	public void insertReaction(ReviewReactionVO vo) {
		sqlSession.insert("review.dao.ReviewDAO.insertReaction", vo);
	}

	@Override
	public void updateReaction(ReviewReactionVO vo) {
		sqlSession.update("review.dao.ReviewDAO.updateReaction", vo);
	}

	@Override
	public void deleteReaction(ReviewReactionVO vo) {
		sqlSession.delete("review.dao.ReviewDAO.deleteReaction", vo);
	}

	@Override
	public void refreshReactionCounts(int reviewNo) {
		sqlSession.update("review.dao.ReviewDAO.refreshReactionCounts", reviewNo);
	}
}
