package com.tiendapos.api.ui;

import com.tiendapos.api.TiendaPosApiApplication;
import javafx.application.Application;
import javafx.scene.Scene;
import javafx.scene.control.Label;
import javafx.scene.layout.VBox;
import javafx.stage.Stage;
import org.springframework.boot.builder.SpringApplicationBuilder;
import org.springframework.context.ConfigurableApplicationContext;

public class TiendaPosDesktopApp extends Application {

    private ConfigurableApplicationContext springContext;

    @Override
    public void init() {
        springContext = new SpringApplicationBuilder(TiendaPosApiApplication.class)
                // Desactiva el servidor web embebido si solo usarás escritorio:
                // .properties("spring.main.web-application-type=none")
                .run();
    }

    @Override
    public void start(Stage stage) {
        Label titulo = new Label("TiendaPOS - Ventana del Cajero");
        VBox root = new VBox(12, titulo);
        Scene scene = new Scene(root, 1366, 768); // Resolución indicada en RNF-07
        stage.setTitle("TiendaPOS");
        stage.setScene(scene);
        stage.show();
    }

    @Override
    public void stop() {
        if (springContext != null) {
            springContext.close();
        }
    }

    public static void main(String[] args) {
        launch(args);
    }
}