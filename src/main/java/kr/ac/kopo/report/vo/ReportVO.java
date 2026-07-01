package kr.ac.kopo.report.vo;

public class ReportVO {

	private int no;
	private int reviewNo;
	private int reporterNo;
	private String reason;
	private String status;
	private String regDate;
	private String reporterNickname;
	private String reviewContent;
	private int reviewMovieNo;
	private String movieTitle;
	private String movieKoreanTitle;

	public ReportVO() {
	}

	public int getNo() {
		return no;
	}

	public void setNo(int no) {
		this.no = no;
	}

	public int getReviewNo() {
		return reviewNo;
	}

	public void setReviewNo(int reviewNo) {
		this.reviewNo = reviewNo;
	}

	public int getReporterNo() {
		return reporterNo;
	}

	public void setReporterNo(int reporterNo) {
		this.reporterNo = reporterNo;
	}

	public String getReason() {
		return reason;
	}

	public void setReason(String reason) {
		this.reason = reason;
	}

	public String getStatus() {
		return status;
	}

	public void setStatus(String status) {
		this.status = status;
	}

	public String getRegDate() {
		return regDate;
	}

	public void setRegDate(String regDate) {
		this.regDate = regDate;
	}

	public String getReporterNickname() {
		return reporterNickname;
	}

	public void setReporterNickname(String reporterNickname) {
		this.reporterNickname = reporterNickname;
	}

	public String getReviewContent() {
		return reviewContent;
	}

	public void setReviewContent(String reviewContent) {
		this.reviewContent = reviewContent;
	}

	public int getReviewMovieNo() {
		return reviewMovieNo;
	}

	public void setReviewMovieNo(int reviewMovieNo) {
		this.reviewMovieNo = reviewMovieNo;
	}

	public String getMovieTitle() {
		return movieTitle;
	}

	public void setMovieTitle(String movieTitle) {
		this.movieTitle = movieTitle;
	}

	public String getMovieKoreanTitle() {
		return movieKoreanTitle;
	}

	public void setMovieKoreanTitle(String movieKoreanTitle) {
		this.movieKoreanTitle = movieKoreanTitle;
	}

}
