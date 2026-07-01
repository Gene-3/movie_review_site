package kr.ac.kopo.favorite.controller;

import java.util.HashMap;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RestController;

import jakarta.servlet.http.HttpSession;
import kr.ac.kopo.favorite.service.FavoriteService;
import kr.ac.kopo.user.vo.UserVO;

@RestController
public class FavoriteController {

	@Autowired
	private FavoriteService favoriteService;

	@PostMapping("/favorite/{movieNo}")
	public Map<String, Object> toggleFavorite(@PathVariable("movieNo") int movieNo,
			HttpSession session) {

		Map<String, Object> result = new HashMap<>();

		UserVO loginUser = (UserVO) session.getAttribute("loginUser");
		if (loginUser == null) {
			result.put("success", false);
			result.put("message", "로그인이 필요합니다");
			return result;
		}

		boolean added = favoriteService.toggleFavorite(loginUser.getNo(), movieNo);
		result.put("success", true);
		result.put("favorited", added);
		result.put("message", added ? "즐겨찾기에 추가되었습니다" : "즐겨찾기에서 제거되었습니다");
		return result;
	}
}
