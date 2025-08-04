package de.kit.cs.tva.sqm;

import de.kit.cs.tva.sqm.PressureSensor;

public class PressureSensorStub implements PressureSensor {
	
	private double value = 1000;

	@Override
	public double value() {
		return value;
	}
	
	public void setValue(double v) {
		value = v;
	}

}
