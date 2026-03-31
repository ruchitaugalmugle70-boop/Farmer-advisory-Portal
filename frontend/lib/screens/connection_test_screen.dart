import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_dotenv/flutter_dotenv.dart';

class ConnectionTestScreen extends StatefulWidget {
  const ConnectionTestScreen({Key? key}) : super(key: key);

  @override
  State<ConnectionTestScreen> createState() => _ConnectionTestScreenState();
}

class _ConnectionTestScreenState extends State<ConnectionTestScreen> {
  late String apiUrl;
  late String mlUrl;
  Map<String, dynamic> testResults = {};

  @override
  void initState() {
    super.initState();
    apiUrl = dotenv.env['API_BASE_URL'] ?? 'http://localhost:5001';
    mlUrl = dotenv.env['ML_BACKEND_URL'] ?? 'http://localhost:5002';
    _runAllTests();
  }

  Future<void> _runAllTests() async {
    setState(() {
      testResults.clear();
    });

    // Test 1: Main Backend
    await _testBackend();

    // Test 2: ML Backend
    await _testMLBackend();

    // Test 3: Commodity Data
    await _testCommodityData();
  }

  Future<void> _testBackend() async {
    try {
      print('🔍 Testing main backend: $apiUrl');
      final response = await http
          .get(Uri.parse(apiUrl))
          .timeout(const Duration(seconds: 10));

      setState(() {
        testResults['backend'] = {
          'status': response.statusCode == 200 ? '✅ PASS' : '❌ FAIL',
          'statusCode': response.statusCode,
          'time': DateTime.now().toString(),
        };
      });
      print('✅ Backend response: ${response.statusCode}');
    } catch (e) {
      setState(() {
        testResults['backend'] = {
          'status': '❌ FAIL',
          'error': e.toString(),
          'time': DateTime.now().toString(),
        };
      });
      print('❌ Backend error: $e');
    }
  }

  Future<void> _testMLBackend() async {
    try {
      print('🔍 Testing ML backend: $mlUrl');
      final response = await http
          .get(Uri.parse(mlUrl))
          .timeout(const Duration(seconds: 10));

      setState(() {
        testResults['mlBackend'] = {
          'status': '✅ Reachable',
          'statusCode': response.statusCode,
          'time': DateTime.now().toString(),
        };
      });
      print('✅ ML Backend reachable: ${response.statusCode}');
    } catch (e) {
      setState(() {
        testResults['mlBackend'] = {
          'status': '❌ Not reachable',
          'error': e.toString(),
          'time': DateTime.now().toString(),
        };
      });
      print('❌ ML Backend error: $e');
    }
  }

  Future<void> _testCommodityData() async {
    try {
      print(
        '🔍 Testing commodity data: $mlUrl/commodity-data?state=Maharashtra&commodity=wheat&acres=2',
      );
      final url =
          '$mlUrl/commodity-data?state=Maharashtra&commodity=wheat&acres=2';
      final startTime = DateTime.now();

      final response = await http
          .get(Uri.parse(url))
          .timeout(const Duration(seconds: 60));

      final endTime = DateTime.now();
      final duration = endTime.difference(startTime);

      setState(() {
        testResults['commodity'] = {
          'status': response.statusCode == 200 ? '✅ PASS' : '❌ FAIL',
          'statusCode': response.statusCode,
          'duration': '${duration.inMilliseconds}ms',
          'response': response.body,
          'time': DateTime.now().toString(),
        };
      });
      print(
        '✅ Commodity data: ${response.statusCode} in ${duration.inMilliseconds}ms',
      );
    } catch (e) {
      setState(() {
        testResults['commodity'] = {
          'status': '❌ FAIL',
          'error': e.toString(),
          'time': DateTime.now().toString(),
        };
      });
      print('❌ Commodity data error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('🔧 Connection Test'),
        backgroundColor: Colors.blue,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '📡 Configuration',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildConfigBox('Main Backend', apiUrl),
            _buildConfigBox('ML Backend', mlUrl),
            const SizedBox(height: 20),
            const Text(
              '🧪 Test Results',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            if (testResults.isEmpty)
              const Text('Running tests...')
            else ...[
              _buildTestResult('Backend Status', testResults['backend']),
              _buildTestResult(
                'ML Backend Reachable',
                testResults['mlBackend'],
              ),
              _buildTestResult('Commodity Data', testResults['commodity']),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _runAllTests,
                child: const Text('🔄 Run Tests Again'),
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              '💡 Troubleshooting Tips:',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              '• Check device is on same WiFi as computer\n'
              '• Verify both backends are running\n'
              '• Ensure firewall allows connections\n'
              '• ML backend may take 30-60s on first request\n'
              '• Check Backend and ml backend logs for errors',
              style: TextStyle(fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConfigBox(String label, String value) {
    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 12, color: Colors.blue)),
        ],
      ),
    );
  }

  Widget _buildTestResult(String label, Map<String, dynamic>? result) {
    if (result == null) return const SizedBox();

    final status = result['status'] ?? 'Unknown';
    final isPass = status.contains('✅');
    final color = isPass ? Colors.green : Colors.red;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        border: Border.all(color: color),
        borderRadius: BorderRadius.circular(8),
        color: isPass
            ? Colors.green.withOpacity(0.1)
            : Colors.red.withOpacity(0.1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$label: $status',
            style: TextStyle(fontWeight: FontWeight.bold, color: color),
          ),
          if (result.containsKey('duration'))
            Text('Duration: ${result['duration']}'),
          if (result.containsKey('statusCode'))
            Text('Status Code: ${result['statusCode']}'),
          if (result.containsKey('error'))
            Text(
              'Error: ${result['error']}',
              style: const TextStyle(color: Colors.red),
            ),
          if (result.containsKey('response'))
            Text(
              'Response: ${result['response']}',
              style: const TextStyle(fontSize: 11),
            ),
        ],
      ),
    );
  }
}
