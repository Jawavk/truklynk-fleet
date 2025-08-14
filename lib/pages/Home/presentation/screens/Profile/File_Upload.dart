import 'dart:convert'; // for base64 encoding
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../../utils/helper_functions.dart';
import '../../../bloc/order_bloc/order_bloc.dart';
import '../../../bloc/order_bloc/order_event.dart';
import '../../../bloc/order_bloc/order_state.dart'; // for location

class FileUploadPage extends StatefulWidget {
  final File? file;
  final int driverRouteSno;

  const FileUploadPage({
    super.key,
    required this.file,
    required this.driverRouteSno,
  });

  @override
  _FileUploadPageState createState() => _FileUploadPageState();
}

class _FileUploadPageState extends State<FileUploadPage> {
  File? _selectedFile;
  OrderBloc orderBloc = OrderBloc();
  bool _isDisposed = false;

  @override
  void initState() {
    super.initState();
    orderBloc = OrderBloc();
    if (widget.file != null) {
      _selectedFile = widget.file;
      orderBloc.add(PickFiles(widget.file!));
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    orderBloc.close();
    super.dispose();
  }

  void _showSnackBar(String message) {
    toast(message: message);
  }

  Future<void> _pickFileFromSource(ImageSource source, int imageQuality) async {
    File? pickedFile = await pickImage(source: source, imageQuality: imageQuality);
    if (pickedFile != null) {
        _selectedFile = pickedFile;
      if (!_isDisposed) {
        orderBloc.add(PickFiles(pickedFile));
      }
    } else {
      _showSnackBar('No file selected.');
    }
  }


  Future<void> _processFile() async {
    if (_selectedFile != null) {
      try {
        Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high);

        // Encode the image to base64
        String base64Image = base64Encode(await _selectedFile!.readAsBytes());
        String timestamp = DateTime.now().toIso8601String();

        // Prepare media data in the format expected by your service
        String mediaUrl =
            'data:image/png;base64,${base64Image}'; // The base64 string is sent as mediaUrl
        String fileType = 'image'; // Adjust this as per the file type
        String fileName =
            _selectedFile!.path.split('/').last; // Get the file name
        String mediaType = 'image'; // Adjust based on media type
        String? thumbnailUrl =
            null; // This would typically be a URL to a thumbnail image if applicable

        // Create a media object (optional depending on your service structure)

        List<Map<String, dynamic>> media = [
          {
            'mediaUrl': mediaUrl,
            'fileType': fileType,
            'fileName': fileName,
            'mediaType': mediaType,
            'thumbnailUrl': thumbnailUrl,
          }
        ];

        orderBloc.add(UpdateRouteEvent(
          latitude: position.latitude,
          longitude: position.longitude,
          media: media, // Pass media data as the 'media' field
          updatedOn: timestamp,
          driverRouteSno: widget.driverRouteSno,
        ));
      } catch (e) {
        _showSnackBar('Error processing file: $e');
      }
    } else {
      _showSnackBar("No file selected");
    }
  }

  // Future<void> _processFile() async {
  //   if (_selectedFile != null) {
  //     try {
  //       Position position = await Geolocator.getCurrentPosition(
  //           desiredAccuracy: LocationAccuracy.high);
  //       String base64Image = base64Encode(await _selectedFile!.readAsBytes());
  //       String timestamp = DateTime.now().toIso8601String();
  //
  //       orderBloc.add(UpdateRouteEvent(
  //         latitude: position.latitude,
  //         longitude: position.longitude,
  //         media: base64Image,
  //         updatedOn: timestamp,
  //         driverRouteSno: widget.driverRouteSno,
  //       ));
  //     } catch (e) {
  //       _showSnackBar('Error processing file: $e');
  //     }
  //   } else {
  //     _showSnackBar("No file selected");
  //   }
  // }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: orderBloc,
      child: BlocConsumer<OrderBloc, OrderState>(
        listener: (context, state) {
          if (state is OrderUploadFailure) {
            _showSnackBar('Error: ${state.error}');
          } else if (state is RouteSuccess) {
            Navigator.of(context).pop(true);
          }
        },
        builder: (context, state) {
          return WillPopScope(
            onWillPop: () async {
              if (state is OrderUploading) {
                _showSnackBar('Please wait while upload completes');
                return false;
              }
              return true;
            },
            child: Scaffold(
              appBar: AppBar(
                title: Text('File Upload'),
                leading: IconButton(
                  icon: Icon(Icons.arrow_back),
                  onPressed: () {
                    if (state is! OrderUploading) {
                      Navigator.of(context).pop();
                    } else {
                      _showSnackBar('Please wait while upload completes');
                    }
                  },
                ),
              ),
              body: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (state is OrderUploading)
                        Center(
                          child: CircularProgressIndicator(),
                        ),
                      if (_selectedFile != null || state is OrderFilePicked)
                        Expanded(
                          child: Container(
                            margin: EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.file(
                                _selectedFile ??
                                    (state is OrderFilePicked
                                        ? (state as OrderFilePicked).file
                                        : File('')),
                                fit: BoxFit.cover,
                                errorBuilder: (context, error, stackTrace) {
                                  return const Center(
                                    child: Icon(
                                      Icons.error_outline,
                                      size: 48,
                                      color: Colors.red,
                                    ),
                                  );
                                },
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: state is OrderUploading
                            ? null
                            : () => _pickFileFromSource(ImageSource.camera, 70),
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.all(16),
                        ),
                        child:  Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.photo_library),
                            SizedBox(width: 8),
                            Text(_selectedFile == null ? 'Select Image' : 'Re-Take'),
                          ],
                        ),
                      ),

                      SizedBox(height: 16),
                      if (_selectedFile != null || state is OrderFilePicked)
                        ElevatedButton(
                          onPressed: state is OrderUploading
                              ? () => null
                              : () => _processFile(),
                          style: ElevatedButton.styleFrom(
                            shadowColor: Theme.of(context).primaryColor,
                            padding: EdgeInsets.all(16),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.arrow_forward),
                              SizedBox(width: 8),
                              Text('Submit'),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
