package kr.ac.kopo.favorite.vo;

public class FavoriteVO {

	private int userNo;
	private int movieNo;
	private String regDate;

	public FavoriteVO() {
	}

	public int getUserNo() { return userNo; }
	public void setUserNo(int userNo) { this.userNo = userNo; }
	public int getMovieNo() { return movieNo; }
	public void setMovieNo(int movieNo) { this.movieNo = movieNo; }
	public String getRegDate() { return regDate; }
	public void setRegDate(String regDate) { this.regDate = regDate; }

	@Override
	public String toString() {
		return "FavoriteVO [userNo=" + userNo + ", movieNo=" + movieNo + "]";
	}
}
