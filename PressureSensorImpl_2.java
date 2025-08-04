package de.kit.cs.tva.sqm;

public class PressureSensorImpl implements PressureSensor {

	@Override
	public double value() {
		double p = 0.0;
		// read hardware
		p = Math.random() * 100000;
		return p;
	}
}
