package kr.ac.kopo.favorite.dao;

import java.util.List;
import kr.ac.kopo.favorite.vo.FavoriteVO;
import kr.ac.kopo.movie.vo.MovieVO;

public interface FavoriteDAO {

	/** 즐겨찾기 추가 */
	void insertFavorite(FavoriteVO favoriteVO);

	/** 즐겨찾기 삭제 */
	void deleteFavorite(FavoriteVO favoriteVO);

	/** 즐겨찾기 여부 확인 */
	int countFavorite(FavoriteVO favoriteVO);

	/** 내 즐겨찾기 영화 목록 */
	List<MovieVO> selectFavoriteMovies(int userNo);
}
