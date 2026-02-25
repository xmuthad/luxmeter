package com.example.luxmeter

import android.content.Context
import android.hardware.Sensor
import android.hardware.SensorEvent
import android.hardware.SensorEventListener
import android.hardware.SensorManager
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.EventChannel
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity(), SensorEventListener {
    private val METHOD_CHANNEL = "com.luxmeter/light_sensor"
    private val EVENT_CHANNEL = "com.luxmeter/light_sensor/events"

    private lateinit var sensorManager: SensorManager
    private var lightSensor: Sensor? = null
    private var eventSink: EventChannel.EventSink? = null

    private var isListening = false
    private var samplingRate = SensorManager.SENSOR_DELAY_NORMAL

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        sensorManager = getSystemService(Context.SENSOR_SERVICE) as SensorManager
        lightSensor = sensorManager.getDefaultSensor(Sensor.TYPE_LIGHT)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isAvailable" -> {
                        result.success(lightSensor != null)
                    }
                    "startListening" -> {
                        val rate = call.argument<Int>("samplingRate") ?: SensorManager.SENSOR_DELAY_NORMAL
                        startListening(rate, result)
                    }
                    "stopListening" -> {
                        stopListening(result)
                    }
                    "getMaxRange" -> {
                        result.success(lightSensor?.maximumRange?.toDouble() ?: 0.0)
                    }
                    "getResolution" -> {
                        result.success(lightSensor?.resolution?.toDouble() ?: 0.0)
                    }
                    else -> result.notImplemented()
                }
            }

        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL)
            .setStreamHandler(object : EventChannel.StreamHandler {
                override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                    eventSink = events
                }
                override fun onCancel(arguments: Any?) {
                    eventSink = null
                }
            })
    }

    private fun startListening(rate: Int, result: MethodChannel.Result) {
        if (isListening) {
            result.success(true)
            return
        }

        lightSensor?.let { sensor ->
            samplingRate = rate
            val success = sensorManager.registerListener(this, sensor, samplingRate)
            isListening = success
            result.success(success)
        } ?: run {
            result.error("NO_SENSOR", "设备没有光线传感器", null)
        }
    }

    private fun stopListening(result: MethodChannel.Result?) {
        if (isListening) {
            sensorManager.unregisterListener(this)
            isListening = false
        }
        result?.success(true)
    }

    override fun onSensorChanged(event: SensorEvent) {
        if (event.sensor.type == Sensor.TYPE_LIGHT) {
            val lux = event.values[0]
            eventSink?.success(lux.toDouble())
        }
    }

    override fun onAccuracyChanged(sensor: Sensor?, accuracy: Int) {
    }

    override fun onDestroy() {
        stopListening(null)
        super.onDestroy()
    }
}
