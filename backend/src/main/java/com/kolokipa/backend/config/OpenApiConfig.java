package com.kolokipa.backend.config;

import io.swagger.v3.oas.models.Components;
import io.swagger.v3.oas.models.OpenAPI;
import io.swagger.v3.oas.models.info.Info;
import io.swagger.v3.oas.models.security.SecurityRequirement;
import io.swagger.v3.oas.models.security.SecurityScheme;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * Describes the API for the generated OpenAPI spec and the Swagger UI.
 * The bearer scheme adds an "Authorize" button, so every protected endpoint
 * can be tried from the browser after pasting a token from /auth/login.
 */
@Configuration
public class OpenApiConfig {

    private static final String BEARER = "bearerAuth";

    @Bean
    public OpenAPI kolokipaOpenApi() {
        return new OpenAPI()
                .info(new Info()
                        .title("KoloKipa API")
                        .version("1.0.0")
                        .description("""
                                REST API for African rotating savings circles (Esusu, Chama, \
                                Stokvel, Tontine). Register or log in to get a JWT, then send it \
                                as "Authorization: Bearer <token>" on every other request."""))
                .addSecurityItem(new SecurityRequirement().addList(BEARER))
                .components(new Components().addSecuritySchemes(BEARER,
                        new SecurityScheme()
                                .type(SecurityScheme.Type.HTTP)
                                .scheme("bearer")
                                .bearerFormat("JWT")));
    }
}
