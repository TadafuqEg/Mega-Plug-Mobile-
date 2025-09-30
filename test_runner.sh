#!/bin/bash

# NeoCharge Theme Test Runner
# This script runs all tests for the neocharge theme functionality

echo "🧪 Running NeoCharge Theme Tests..."
echo "=================================="

# Set test mode
export FLUTTER_TEST=true

# Run FirebaseStationModel tests
echo "📊 Running FirebaseStationModel Tests..."
flutter test test/domain/entities/firebase/station_model_test.dart --reporter=expanded

if [ $? -eq 0 ]; then
    echo "✅ FirebaseStationModel tests passed"
else
    echo "❌ FirebaseStationModel tests failed"
    exit 1
fi

echo ""

# Run InterfaceStationsController tests
echo "🎮 Running InterfaceStationsController Tests..."
flutter test test/presentation/interface_controllers/interface_stations_controller_test.dart --reporter=expanded

if [ $? -eq 0 ]; then
    echo "✅ InterfaceStationsController tests passed"
else
    echo "❌ InterfaceStationsController tests failed"
    exit 1
fi

echo ""

# Run NeoChargeStationsScreen tests
echo "📱 Running NeoChargeStationsScreen Tests..."
flutter test test/presentation/examples/neocharge_stations_screen_test.dart --reporter=expanded

if [ $? -eq 0 ]; then
    echo "✅ NeoChargeStationsScreen tests passed"
else
    echo "❌ NeoChargeStationsScreen tests failed"
    exit 1
fi

echo ""
echo "🎉 All NeoCharge Theme Tests Completed Successfully!"
echo "=================================================="

# Run all tests together for coverage
echo "📈 Running All Tests with Coverage..."
flutter test --coverage --reporter=expanded

if [ $? -eq 0 ]; then
    echo "✅ All tests with coverage completed"
    echo "📊 Coverage report generated in coverage/lcov.info"
else
    echo "❌ Some tests failed"
    exit 1
fi

echo ""
echo "🏁 Test Suite Complete!"
