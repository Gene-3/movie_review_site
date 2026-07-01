package kr.ac.kopo.report.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import kr.ac.kopo.report.dao.ReportDAO;
import kr.ac.kopo.report.vo.ReportVO;

@Service
public class ReportService {

	@Autowired
	private ReportDAO reportDAO;

	public void addReport(ReportVO reportVO) {
		reportDAO.insert(reportVO);
	}

	public List<ReportVO> getAllReports() {
		return reportDAO.selectAll();
	}

	public List<ReportVO> getPendingReports() {
		return reportDAO.selectPending();
	}

	public int countPending() {
		return reportDAO.countPending();
	}

	public void resolveReport(int no) {
		ReportVO reportVO = new ReportVO();
		reportVO.setNo(no);
		reportVO.setStatus("RESOLVED");
		reportDAO.updateStatus(reportVO);
	}

	public void dismissReport(int no) {
		ReportVO reportVO = new ReportVO();
		reportVO.setNo(no);
		reportVO.setStatus("DISMISSED");
		reportDAO.updateStatus(reportVO);
	}

	public void deleteReportsByReviewNo(int reviewNo) {
		reportDAO.deleteByReviewNo(reviewNo);
	}

}
