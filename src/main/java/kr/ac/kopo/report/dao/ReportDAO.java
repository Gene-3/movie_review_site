package kr.ac.kopo.report.dao;

import java.util.List;

import kr.ac.kopo.report.vo.ReportVO;

public interface ReportDAO {

	void insert(ReportVO reportVO);

	List<ReportVO> selectAll();

	List<ReportVO> selectPending();

	int countPending();

	void updateStatus(ReportVO reportVO);

	void deleteByReviewNo(int reviewNo);

}
