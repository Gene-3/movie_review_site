package kr.ac.kopo.report.dao;

import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import kr.ac.kopo.report.vo.ReportVO;

@Repository
public class ReportDAOImpl implements ReportDAO {

	@Autowired
	private SqlSessionTemplate sqlSession;

	private static final String NAMESPACE = "report.dao.ReportDAO.";

	@Override
	public void insert(ReportVO reportVO) {
		sqlSession.insert(NAMESPACE + "insert", reportVO);
	}

	@Override
	public List<ReportVO> selectAll() {
		return sqlSession.selectList(NAMESPACE + "selectAll");
	}

	@Override
	public List<ReportVO> selectPending() {
		return sqlSession.selectList(NAMESPACE + "selectPending");
	}

	@Override
	public int countPending() {
		return sqlSession.selectOne(NAMESPACE + "countPending");
	}

	@Override
	public void updateStatus(ReportVO reportVO) {
		sqlSession.update(NAMESPACE + "updateStatus", reportVO);
	}

	@Override
	public void deleteByReviewNo(int reviewNo) {
		sqlSession.delete(NAMESPACE + "deleteByReviewNo", reviewNo);
	}

}
