
package com.example.demo;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

import java.time.Instant;
import java.util.Map;

@RestController
public class HelloController {

  @GetMapping("/health")
  public Map<String, Object> health() {
    return Map.of(
      "status", "OK",
      "time", Instant.now().toString()
    );
  }

  @GetMapping("/")
  public Map<String, Object> hello() {
    return Map.of(
      "message", "Hello from Java + Maven + Docker!",
      "timestamp", Instant.now().toString()
    );
  }
}
