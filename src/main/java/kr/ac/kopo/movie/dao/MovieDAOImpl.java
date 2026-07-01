package kr.ac.kopo.movie.dao;

import java.util.List;
import java.util.Map;

import org.mybatis.spring.SqlSessionTemplate;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Repository;

import kr.ac.kopo.movie.vo.MovieVO;

@Repository
public class MovieDAOImpl implements MovieDAO {

	@Autowired
	private SqlSessionTemplate sqlSessionTemplate;

	@Override public List<MovieVO> selectList() { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectList"); }
	@Override public MovieVO selectOne(int movieNo) { return sqlSessionTemplate.selectOne("movie.dao.MovieDAO.selectOne", movieNo); }
	@Override public List<MovieVO> searchByKeyword(String keyword) { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.searchByKeyword", keyword); }
	@Override public void updateStats(MovieVO movieVO) { sqlSessionTemplate.update("movie.dao.MovieDAO.updateStats", movieVO); }
	@Override public List<MovieVO> selectByGenre(String genre) { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectByGenre", genre); }
	@Override public List<MovieVO> selectTopRated() { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectTopRated"); }
	@Override public List<MovieVO> selectMostReviewed() { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectMostReviewed"); }
	@Override public List<MovieVO> selectNewMovies() { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectNewMovies"); }
	@Override public List<MovieVO> selectByGenreLimit(Map<String, Object> params) { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectByGenreLimit", params); }
	@Override public List<MovieVO> selectListSorted(Map<String, Object> params) { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectListSorted", params); }
	@Override public List<MovieVO> selectForAutocomplete(String keyword) { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectForAutocomplete", keyword); }
	@Override public int selectTotalCount() { return sqlSessionTemplate.selectOne("movie.dao.MovieDAO.selectTotalCount"); }
	@Override public List<MovieVO> selectByCountryGenreLimit(Map<String, Object> params) { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectByCountryGenreLimit", params); }
	@Override public List<MovieVO> selectByDirector(String director) { return sqlSessionTemplate.selectList("movie.dao.MovieDAO.selectByDirector", director); }
	@Override public void insert(MovieVO movieVO) { sqlSessionTemplate.insert("movie.dao.MovieDAO.insert", movieVO); }
	@Override public void update(MovieVO movieVO) { sqlSessionTemplate.update("movie.dao.MovieDAO.update", movieVO); }
	@Override public void delete(int movieNo) { sqlSessionTemplate.delete("movie.dao.MovieDAO.delete", movieNo); }
}
