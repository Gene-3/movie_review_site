package kr.ac.kopo.movie.service;

import java.util.HashMap;
import java.util.List;
import java.util.Map;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import kr.ac.kopo.movie.dao.MovieDAO;
import kr.ac.kopo.movie.vo.MovieVO;

@Service
public class MovieService {

	@Autowired
	private MovieDAO movieDAO;

	public List<MovieVO> selectAllMovie() { return movieDAO.selectList(); }
	public MovieVO selectMovieByNo(int movieNo) { return movieDAO.selectOne(movieNo); }
	public List<MovieVO> searchMovie(String keyword) { return movieDAO.searchByKeyword(keyword); }
	public void updateMovieStats(int movieNo) {
		MovieVO movie = movieDAO.selectOne(movieNo);
		if (movie != null) movieDAO.updateStats(movie);
	}
	public List<MovieVO> selectByGenre(String genre) { return movieDAO.selectByGenre(genre); }
	public List<MovieVO> selectTopRated() { return movieDAO.selectTopRated(); }
	public List<MovieVO> selectMostReviewed() { return movieDAO.selectMostReviewed(); }
	public List<MovieVO> selectNewMovies() { return movieDAO.selectNewMovies(); }
	public List<MovieVO> selectByGenreLimit(String genre, int limit) {
		Map<String, Object> p = new HashMap<>();
		p.put("genre", genre);
		p.put("limit", limit);
		return movieDAO.selectByGenreLimit(p);
	}
	public List<MovieVO> selectListSorted(String sort, int page, int size) {
		Map<String, Object> p = new HashMap<>();
		p.put("sort", sort);
		p.put("offset", page * size);
		p.put("limit", size);
		return movieDAO.selectListSorted(p);
	}
	public List<MovieVO> selectForAutocomplete(String keyword) {
		return movieDAO.selectForAutocomplete(keyword);
	}
	public int selectTotalCount() { return movieDAO.selectTotalCount(); }
	public List<MovieVO> selectKoreanByGenre(String genre, int limit) {
		Map<String, Object> p = new HashMap<>();
		p.put("country", "South Korea");
		p.put("genre", genre);
		p.put("limit", limit);
		return movieDAO.selectByCountryGenreLimit(p);
	}
	public List<MovieVO> selectByDirector(String director) { return movieDAO.selectByDirector(director); }
	public void addMovie(MovieVO movieVO) { movieDAO.insert(movieVO); }
	public void updateMovie(MovieVO movieVO) { movieDAO.update(movieVO); }
	public void deleteMovie(int movieNo) { movieDAO.delete(movieNo); }
}
