package kr.ac.kopo.user.vo;

public class UserVO {

	private int no;
	private String username;
	private String nickname;
	private String faceRegistered;
	private String faceEncoding;
	private String regDate;
	private String password;
	private String role;

	public UserVO() {
	}

	public int getNo() {
		return no;
	}

	public void setNo(int no) {
		this.no = no;
	}

	public String getUsername() {
		return username;
	}

	public void setUsername(String username) {
		this.username = username;
	}

	public String getNickname() {
		return nickname;
	}

	public void setNickname(String nickname) {
		this.nickname = nickname;
	}

	public String getFaceRegistered() {
		return faceRegistered;
	}

	public void setFaceRegistered(String faceRegistered) {
		this.faceRegistered = faceRegistered;
	}

	public String getFaceEncoding() {
		return faceEncoding;
	}

	public void setFaceEncoding(String faceEncoding) {
		this.faceEncoding = faceEncoding;
	}

	public String getRegDate() {
		return regDate;
	}

	public void setRegDate(String regDate) {
		this.regDate = regDate;
	}

	public String getPassword() { return password; }
	public void setPassword(String password) { this.password = password; }
	public String getRole() { return role; }
	public void setRole(String role) { this.role = role; }
	public boolean isAdmin() { return "ADMIN".equals(role); }

	@Override
	public String toString() {
		return "UserVO [no=" + no + ", username=" + username + ", nickname=" + nickname
				+ ", faceRegistered=" + faceRegistered + ", role=" + role + "]";
	}

}
