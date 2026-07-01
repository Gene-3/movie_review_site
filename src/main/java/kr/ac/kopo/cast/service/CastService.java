package kr.ac.kopo.cast.service;

import java.util.List;

import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;

import kr.ac.kopo.cast.dao.CastDAO;
import kr.ac.kopo.cast.vo.CastVO;
import kr.ac.kopo.movie.vo.MovieVO;

@Service
public class CastService {

	@Autowired
	private CastDAO castDAO;

	public List<CastVO> selectCastByMovie(int movieNo) {
		return castDAO.selectByMovie(movieNo);
	}

	public List<MovieVO> searchMoviesByActor(String actorName) {
		return castDAO.selectMoviesByActor(actorName);
	}
}
