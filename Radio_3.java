package brickcontroller.decorator.features;

import brickcontroller.decorator.PopulationComponent;
import brickcontroller.decorator.PopulationDecorator;
import javafx.geometry.Pos;
import javafx.scene.control.Label;
import javafx.scene.control.Spinner;
import javafx.scene.control.SpinnerValueFactory.IntegerSpinnerValueFactory;
import javafx.scene.layout.HBox;
import javafx.scene.layout.VBox;

public class Radio extends PopulationDecorator {

	private int frequency = 1;

	public int getFrequency() {
		return frequency;
	}

	public void setFrequency(int f) {
		if (f > 0 && f < 11)
			frequency = f;
	}

	public Radio(PopulationComponent component) {
		super(component);
	}
	
	@Override
	public void populate(VBox root) {
		component.populate(root);

		var valueFactory = new IntegerSpinnerValueFactory(1, 10);
		var spinner = new Spinner<>(valueFactory);
		spinner.setMaxWidth(100);
		spinner.valueProperty().addListener((observableValue, oldValue, newValue) -> this.setFrequency(newValue));
		var hradio = new HBox(new Label("Radio channel:"), spinner);
		hradio.setAlignment(Pos.CENTER_LEFT);
		hradio.setSpacing(10);
		root.getChildren().add(hradio);
	}

}
