package com.cvmatch.api;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;

@SpringBootApplication
public class CvmatchApiApplication {

	public static void main(String[] args) {
		SpringApplication.run(CvmatchApiApplication.class, args);
		System.out.println("Cvmatch API is running...");
	}

}
