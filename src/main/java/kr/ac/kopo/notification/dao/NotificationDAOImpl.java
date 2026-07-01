package kr.ac.kopo.notification.dao;

import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import kr.ac.kopo.notification.vo.NotificationVO;

@Repository
public class NotificationDAOImpl implements NotificationDAO {

	@Autowired
	private SqlSessionTemplate sqlSession;

	private static final String NAMESPACE = "notification.dao.NotificationDAO.";

	@Override
	public void insert(NotificationVO notificationVO) {
		sqlSession.insert(NAMESPACE + "insert", notificationVO);
	}

	@Override
	public List<NotificationVO> selectByUser(int userNo) {
		return sqlSession.selectList(NAMESPACE + "selectByUser", userNo);
	}

	@Override
	public int countUnread(int userNo) {
		return sqlSession.selectOne(NAMESPACE + "countUnread", userNo);
	}

	@Override
	public void markRead(int no) {
		sqlSession.update(NAMESPACE + "markRead", no);
	}

	@Override
	public void markAllRead(int userNo) {
		sqlSession.update(NAMESPACE + "markAllRead", userNo);
	}

}
