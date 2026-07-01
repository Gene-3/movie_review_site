package kr.ac.kopo.movie.vo;

public class MovieVO {

	private int no;
	private String title;
	private String originalTitle;
	private String koreanTitle;
	private int releaseYear;
	private double avgRating;
	private int reviewCount;
	private String posterUrl;
	private String genre;
	private String isNew;
	private String backdropUrl;
	private String director;
	private String synopsis;
	private int runtime;
	private String country;
	private String ageRating;

	public MovieVO() {
	}

	public int getNo() {
		return no;
	}

	public void setNo(int no) {
		this.no = no;
	}

	public String getTitle() {
		return title;
	}

	public void setTitle(String title) {
		this.title = title;
	}

	public String getOriginalTitle() {
		return originalTitle;
	}

	public void setOriginalTitle(String originalTitle) {
		this.originalTitle = originalTitle;
	}

	public String getKoreanTitle() {
		return koreanTitle;
	}

	public void setKoreanTitle(String koreanTitle) {
		this.koreanTitle = koreanTitle;
	}

	public int getReleaseYear() {
		return releaseYear;
	}

	public void setReleaseYear(int releaseYear) {
		this.releaseYear = releaseYear;
	}

	public double getAvgRating() {
		return avgRating;
	}

	public void setAvgRating(double avgRating) {
		this.avgRating = avgRating;
	}

	public int getReviewCount() {
		return reviewCount;
	}

	public void setReviewCount(int reviewCount) {
		this.reviewCount = reviewCount;
	}

	public String getPosterUrl() {
		return posterUrl;
	}

	public void setPosterUrl(String posterUrl) {
		this.posterUrl = posterUrl;
	}

	public String getGenre() {
		return genre;
	}

	public void setGenre(String genre) {
		this.genre = genre;
	}

	public String getIsNew() { return isNew; }
	public void setIsNew(String isNew) { this.isNew = isNew; }
	public String getBackdropUrl() { return backdropUrl; }
	public void setBackdropUrl(String backdropUrl) { this.backdropUrl = backdropUrl; }
	public String getDirector() { return director; }
	public void setDirector(String director) { this.director = director; }
	public String getSynopsis() { return synopsis; }
	public void setSynopsis(String synopsis) { this.synopsis = synopsis; }
	public int getRuntime() { return runtime; }
	public void setRuntime(int runtime) { this.runtime = runtime; }
	public String getCountry() { return country; }
	public void setCountry(String country) { this.country = country; }
	public String getAgeRating() { return ageRating; }
	public void setAgeRating(String ageRating) { this.ageRating = ageRating; }

	@Override
	public String toString() {
		return "MovieVO [no=" + no + ", title=" + title + ", releaseYear=" + releaseYear
				+ ", avgRating=" + avgRating + ", reviewCount=" + reviewCount + "]";
	}

}
