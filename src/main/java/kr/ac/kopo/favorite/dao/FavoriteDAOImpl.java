package kr.ac.kopo.favorite.dao;

import java.util.List;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import kr.ac.kopo.favorite.vo.FavoriteVO;
import kr.ac.kopo.movie.vo.MovieVO;

@Repository
public class FavoriteDAOImpl implements FavoriteDAO {

	@Autowired
	private SqlSessionTemplate sqlSession;

	@Override
	public void insertFavorite(FavoriteVO favoriteVO) {
		sqlSession.insert("favorite.dao.FavoriteDAO.insert", favoriteVO);
	}

	@Override
	public void deleteFavorite(FavoriteVO favoriteVO) {
		sqlSession.delete("favorite.dao.FavoriteDAO.delete", favoriteVO);
	}

	@Override
	public int countFavorite(FavoriteVO favoriteVO) {
		return sqlSession.selectOne("favorite.dao.FavoriteDAO.count", favoriteVO);
	}

	@Override
	public List<MovieVO> selectFavoriteMovies(int userNo) {
		return sqlSession.selectList("favorite.dao.FavoriteDAO.selectMovies", userNo);
	}
}
