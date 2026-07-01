package kr.ac.kopo.user.dao;

import java.util.List;

import kr.ac.kopo.user.vo.UserVO;

public interface UserDAO {

	void insertUser(UserVO userVO);
	UserVO selectByUsername(String username);
	UserVO selectByNickname(String nickname);
	List<UserVO> selectAllFaceUsers();
	UserVO selectByNo(int no);
	List<UserVO> selectAll();
	void deleteByNo(int no);
	void updateNickname(UserVO userVO);
	void updatePassword(UserVO userVO);
	void updateFace(UserVO userVO);
}
