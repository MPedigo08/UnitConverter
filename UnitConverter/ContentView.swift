//
//  ContentView.swift
//  UnitConverter
//
//  Created by Michael Pedigo on 9/18/25.
//

import SwiftUI

struct ContentView: View {
    enum Category: String, CaseIterable, Identifiable {
        case length = "Length"
        case temperature = "Temperature"
        case volume = "Volume"
        case time = "Time"
        var id: String { rawValue }
    }

    @State private var category: Category = .length
    @State private var inputValue = 0.0
    @State private var inputUnit = ""
    @State private var outputUnit = ""

    let units: [Category: [String]] = [
        .length: ["Meters", "Kilometers", "Feet", "Yards", "Miles"],
        .temperature: ["Celsius", "Fahrenheit", "Kelvin"],
        .volume: ["Milliliters", "Liters", "Cups", "Pints", "Gallons"],
        .time: ["Seconds", "Minutes", "Hours", "Days"]
    ]

    var convertedValue: Double {
        switch category {
        case .length:
            let factors = ["Meters": 1, "Kilometers": 1000, "Feet": 0.3048, "Yards": 0.9144, "Miles": 1609.34]
            guard let inputFactor = factors[inputUnit], let outputFactor = factors[outputUnit] else { return 0 }
            let meters = inputValue * inputFactor
            return meters / outputFactor

        case .volume:
            let factors = ["Milliliters": 1, "Liters": 1000, "Cups": 240, "Pints": 473.176, "Gallons": 3785.41]
            guard let inputFactor = factors[inputUnit],
                  let outputFactor = factors[outputUnit] else {
                return 0 }
            let milliliters = inputValue * inputFactor
            return milliliters / outputFactor

        case .time:
            let factors: [String: Double] = ["Seconds": 1, "Minutes": 60, "Hours": 3600, "Days": 86400]
                let inputFactor = factors[inputUnit] ?? 1.0
                let outputFactor = factors[outputUnit] ?? 1.0
            let valueInSeconds = inputValue * inputFactor
            return valueInSeconds / outputFactor

        case .temperature:
            return convertTemperature(value: inputValue, from: inputUnit, to: outputUnit)
        }
    }

    func convertTemperature(value: Double, from input: String, to output: String) -> Double {
        var celsius: Double

        switch input {
        case "Celsius": celsius = value
        case "Fahrenheit": celsius = (value - 32) * 5 / 9
        case "Kelvin": celsius = value - 273.15
        default: return 0
        }

        switch output {
        case "Celsius": return celsius
        case "Fahrenheit": return celsius * 9 / 5 + 32
        case "Kelvin": return celsius + 273.15
        default: return 0
        }
    }

    var body: some View {
        NavigationView {
            Form {
                Section("Conversion Type") {
                    Picker("Category", selection: $category) {
                        ForEach(Category.allCases) { Text($0.rawValue) }
                    }
                    .pickerStyle(.segmented)
                    .onChange(of: category) {
                        inputUnit = units[category]?.first ?? ""
                        outputUnit = units[category]?.first ?? ""
                    }
                }

                Section("Input") {
                    TextField("Enter value", value: $inputValue, format: .number)
                        .keyboardType(.decimalPad)

                    Picker("From", selection: $inputUnit) {
                        ForEach(units[category] ?? [], id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)
                }

                Section("Output") {
                    Picker("To", selection: $outputUnit) {
                        ForEach(units[category] ?? [], id: \.self) { Text($0) }
                    }
                    .pickerStyle(.segmented)

                    Text("\(convertedValue.formatted()) \(outputUnit)")
                        .font(.headline)
                }
            }
            .navigationTitle("Universal Converter")
            .onAppear {
                inputUnit = units[category]?.first ?? ""
                outputUnit = units[category]?.first ?? ""
            }
        }
    }
}
