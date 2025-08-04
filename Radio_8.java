package brickcontroller.template.features;

import brickcontroller.template.BrickController;
import javafx.geometry.Pos;
import javafx.scene.control.Label;
import javafx.scene.control.Spinner;
import javafx.scene.control.SpinnerValueFactory.IntegerSpinnerValueFactory;
import javafx.scene.layout.HBox;
import javafx.scene.layout.VBox;

public class Radio extends Light {
	
	private int frequency = 1;

	public int getFrequency() {
		return frequency;
	}

	public void setFrequency(int f) {
		if (f > 0 && f < 11)
			frequency = f;
	}

	@Override
	public void populate(VBox root) {
		super.populate(root);
		var valueFactory = new IntegerSpinnerValueFactory(1, 10);
		var spinner = new Spinner<>(valueFactory);
		spinner.setMaxWidth(100);
		spinner.valueProperty().addListener((observableValue, oldValue, newValue) -> this.setFrequency(newValue));
		var hradio = new HBox(new Label("Radio channel:"), spinner);
		hradio.setAlignment(Pos.CENTER_LEFT);
		hradio.setSpacing(10);
		root.getChildren().add(hradio);		
	}
	
	public static void main(String[] args) {
		launch(args);
	}
}