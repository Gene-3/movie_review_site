package kr.ac.kopo.favorite.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import kr.ac.kopo.favorite.dao.FavoriteDAO;
import kr.ac.kopo.favorite.vo.FavoriteVO;
import kr.ac.kopo.movie.vo.MovieVO;

@Service
public class FavoriteService {

	@Autowired
	private FavoriteDAO favoriteDAO;

	/**
	 * 즐겨찾기 토글 (있으면 삭제, 없으면 추가)
	 */
	public boolean toggleFavorite(int userNo, int movieNo) {
		FavoriteVO vo = new FavoriteVO();
		vo.setUserNo(userNo);
		vo.setMovieNo(movieNo);

		int count = favoriteDAO.countFavorite(vo);
		if (count > 0) {
			favoriteDAO.deleteFavorite(vo);
			return false;
		} else {
			favoriteDAO.insertFavorite(vo);
			return true;
		}
	}

	public boolean isFavorite(int userNo, int movieNo) {
		FavoriteVO vo = new FavoriteVO();
		vo.setUserNo(userNo);
		vo.setMovieNo(movieNo);
		return favoriteDAO.countFavorite(vo) > 0;
	}

	public List<MovieVO> getFavoriteMovies(int userNo) {
		return favoriteDAO.selectFavoriteMovies(userNo);
	}
}
