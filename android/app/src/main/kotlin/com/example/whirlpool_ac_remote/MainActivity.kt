package com.example.whirlpool_ac_remote

import android.content.Context
import android.hardware.ConsumerIrManager
import android.util.Log
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.MethodChannel.Result

class MainActivity : FlutterActivity() {
    private val CHANNEL = "ir_channel"
    private val TAG = "IRRemoteNative"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call: MethodCall, result: Result ->
            if (call.method == "sendIR") {
                Log.d(TAG, "sendIR method called")
                val irManager = getSystemService(Context.CONSUMER_IR_SERVICE) as ConsumerIrManager
                if (!irManager.hasIrEmitter()) {
                    Log.e(TAG, "Device has no IR Emitter")
                    result.error("UNAVAILABLE", "IR Emitter not available.", null)
                    return@setMethodCallHandler
                }

                val reqFreq = call.argument<Any>("frequency")
                var frequency = if (reqFreq is Number) reqFreq.toInt() else 38000
                val patternArgs = call.argument<List<*>>("pattern")

                if (patternArgs != null) {
                    try {
                        val supportedFreqs = irManager.carrierFrequencies
                        var isFreqSupported = false
                        for (range in supportedFreqs) {
                            if (frequency >= range.minFrequency && frequency <= range.maxFrequency) {
                                isFreqSupported = true
                                break
                            }
                        }

                        if (!isFreqSupported && supportedFreqs.isNotEmpty()) {
                            // Find the closest supported frequency block
                            var closestFreq = frequency
                            var minDiff = Int.MAX_VALUE
                            for (range in supportedFreqs) {
                                val diffToMin = Math.abs(frequency - range.minFrequency)
                                val diffToMax = Math.abs(frequency - range.maxFrequency)
                                if (diffToMin < minDiff) {
                                    minDiff = diffToMin
                                    closestFreq = range.minFrequency
                                }
                                if (diffToMax < minDiff) {
                                    minDiff = diffToMax
                                    closestFreq = range.maxFrequency
                                }
                            }
                            Log.w(TAG, "Requested frequency $frequency is not supported. Snapping to nearest: $closestFreq")
                            frequency = closestFreq
                        }

                        val pattern = IntArray(patternArgs.size)
                        for (i in patternArgs.indices) {
                            pattern[i] = (patternArgs[i] as? Number)?.toInt() ?: 0
                        }

                        Log.d(TAG, "Attempting to transmit IR. Freq: $frequency, Pattern size: ${pattern.size}. Odd length: ${pattern.size % 2 != 0}")

                        irManager.transmit(frequency, pattern)
                        Log.d(TAG, "Transmitted IR successfully")
                        result.success(true)
                    } catch (e: Exception) {
                        Log.e(TAG, "Exception transmitting IR", e)
                        result.error("TRANSMIT_ERROR", e.message, null)
                    }
                } else {
                    Log.e(TAG, "Pattern is null")
                    result.error("INVALID_ARGUMENT", "Invalid pattern.", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }
}
