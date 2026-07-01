package kr.ac.kopo.notification.dao;

import java.util.List;

import kr.ac.kopo.notification.vo.NotificationVO;

public interface NotificationDAO {

	void insert(NotificationVO notificationVO);

	List<NotificationVO> selectByUser(int userNo);

	int countUnread(int userNo);

	void markRead(int no);

	void markAllRead(int userNo);

}
