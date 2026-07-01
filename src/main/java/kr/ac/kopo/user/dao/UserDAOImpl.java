package kr.ac.kopo.user.dao;

import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import kr.ac.kopo.user.vo.UserVO;

@Repository
public class UserDAOImpl implements UserDAO {

	@Autowired
	private SqlSessionTemplate sqlSession;

	@Override
	public void insertUser(UserVO userVO) {
		sqlSession.insert("user.dao.UserDAO.insert", userVO);
	}

	@Override
	public UserVO selectByUsername(String username) {
		return sqlSession.selectOne("user.dao.UserDAO.selectByUsername", username);
	}

	@Override
	public UserVO selectByNickname(String nickname) {
		return sqlSession.selectOne("user.dao.UserDAO.selectByNickname", nickname);
	}

	@Override
	public List<UserVO> selectAllFaceUsers() {
		return sqlSession.selectList("user.dao.UserDAO.selectAllFaceUsers");
	}

	@Override
	public UserVO selectByNo(int no) {
		return sqlSession.selectOne("user.dao.UserDAO.selectByNo", no);
	}

	@Override
	public List<UserVO> selectAll() {
		return sqlSession.selectList("user.dao.UserDAO.selectAll");
	}

	@Override
	public void deleteByNo(int no) {
		sqlSession.delete("user.dao.UserDAO.deleteByNo", no);
	}

	@Override
	public void updateNickname(UserVO userVO) {
		sqlSession.update("user.dao.UserDAO.updateNickname", userVO);
	}

	@Override
	public void updatePassword(UserVO userVO) {
		sqlSession.update("user.dao.UserDAO.updatePassword", userVO);
	}

	@Override
	public void updateFace(UserVO userVO) {
		sqlSession.update("user.dao.UserDAO.updateFace", userVO);
	}

}
