package kr.ac.kopo.notification.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import kr.ac.kopo.notification.dao.NotificationDAO;
import kr.ac.kopo.notification.vo.NotificationVO;

@Service
public class NotificationService {

	@Autowired
	private NotificationDAO notificationDAO;

	public void sendNotification(int userNo, String message, int reviewNo) {
		NotificationVO vo = new NotificationVO();
		vo.setUserNo(userNo);
		vo.setMessage(message);
		vo.setReviewNo(reviewNo);
		notificationDAO.insert(vo);
	}

	public List<NotificationVO> getByUser(int userNo) {
		return notificationDAO.selectByUser(userNo);
	}

	public int countUnread(int userNo) {
		return notificationDAO.countUnread(userNo);
	}

	public void markRead(int no) {
		notificationDAO.markRead(no);
	}

	public void markAllRead(int userNo) {
		notificationDAO.markAllRead(userNo);
	}

}
