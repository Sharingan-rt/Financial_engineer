package com.fraudlens.config;

import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Contact;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.info.License;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

@Configuration
public class AppConfig {

    @Bean
    public OpenAPI fraudLensOpenAPI() {
        return new OpenAPI()
                .info(new Info()
                        .title("FraudLens API")
                        .description("Real-Time Banking Transaction Intelligence & Fraud Monitoring Platform")
                        .version("1.0.0")
                        .contact(new Contact()
                                .name("FraudLens Engineering")
                                .email("engineering@fraudlens.io"))
                        .license(new License()
                                .name("MIT License")
                                .url("https://opensource.org/licenses/MIT")));
    }
}
