package kr.ac.kopo.cast.vo;

public class CastVO {

	private int no;
	private int movieNo;
	private String actorName;
	private String charName;
	private int ord;

	public CastVO() {
	}

	public int getNo() { return no; }
	public void setNo(int no) { this.no = no; }
	public int getMovieNo() { return movieNo; }
	public void setMovieNo(int movieNo) { this.movieNo = movieNo; }
	public String getActorName() { return actorName; }
	public void setActorName(String actorName) { this.actorName = actorName; }
	public String getCharName() { return charName; }
	public void setCharName(String charName) { this.charName = charName; }
	public int getOrd() { return ord; }
	public void setOrd(int ord) { this.ord = ord; }

	@Override
	public String toString() {
		return "CastVO [actorName=" + actorName + ", charName=" + charName + "]";
	}
}
