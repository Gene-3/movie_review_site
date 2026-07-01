package kr.ac.kopo.review.vo;

public class ReviewVO {

	private int no;
	private int movieNo;
	private int userNo;
	private double rating;
	private String content;
	private String regDate;
	private String nickname;
	private int likeCount;
	private int dislikeCount;
	private String movieTitle;
	private String movieKoreanTitle;
	private String guestName;

	public ReviewVO() {
	}

	public int getNo() {
		return no;
	}

	public void setNo(int no) {
		this.no = no;
	}

	public int getMovieNo() {
		return movieNo;
	}

	public void setMovieNo(int movieNo) {
		this.movieNo = movieNo;
	}

	public int getUserNo() {
		return userNo;
	}

	public void setUserNo(int userNo) {
		this.userNo = userNo;
	}

	public double getRating() {
		return rating;
	}

	public void setRating(double rating) {
		this.rating = rating;
	}

	public String getContent() {
		return content;
	}

	public void setContent(String content) {
		this.content = content;
	}

	public String getRegDate() {
		return regDate;
	}

	public void setRegDate(String regDate) {
		this.regDate = regDate;
	}

	public String getNickname() {
		return nickname;
	}

	public void setNickname(String nickname) {
		this.nickname = nickname;
	}

	public int getLikeCount() { return likeCount; }
	public void setLikeCount(int likeCount) { this.likeCount = likeCount; }
	public int getDislikeCount() { return dislikeCount; }
	public void setDislikeCount(int dislikeCount) { this.dislikeCount = dislikeCount; }
	public String getMovieTitle() { return movieTitle; }
	public void setMovieTitle(String movieTitle) { this.movieTitle = movieTitle; }
	public String getMovieKoreanTitle() { return movieKoreanTitle; }
	public void setMovieKoreanTitle(String movieKoreanTitle) { this.movieKoreanTitle = movieKoreanTitle; }
	public String getGuestName() { return guestName; }
	public void setGuestName(String guestName) { this.guestName = guestName; }

	@Override
	public String toString() {
		return "ReviewVO [no=" + no + ", movieNo=" + movieNo + ", rating=" + rating
				+ ", content=" + content + ", regDate=" + regDate + "]";
	}

}
