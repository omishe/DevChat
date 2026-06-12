//
//  ViewController.swift
//  DevChat
//
//  Created by Omishe Hernandez on 06/06/26.
//

import UIKit
import AVFoundation
import Photos
import FirebaseAuth

class CameraVC: UIViewController {
    
    @IBOutlet weak var previewView: UIView!
    
    @IBOutlet weak var cameraBtn: UIButton!
    @IBOutlet weak var recordBtn: UIButton!
    @IBOutlet weak var imagePreview: UIView!
    
    @IBOutlet weak var unavailableCameraLbl: UILabel!
    
    // Capture Session
     var session: AVCaptureSession?
     // Photo Output
     let output = AVCapturePhotoOutput()
     // Video Preview
     let previewLayer = AVCaptureVideoPreviewLayer()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        unavailableCameraLbl.isHidden = true
        previewView.layer.addSublayer(previewLayer)
        
        imagePreview.backgroundColor = .clear
        imagePreview.isOpaque = false
        
        checkCameraPermissions()
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        previewLayer.frame = view.bounds
    }
    
    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        
        performSegue(withIdentifier: "LoginVC", sender: nil)
        
        /*guard Auth.auth().currentUser != nil else {
            performSegue(withIdentifier: "LoginVC", sender: nil)
            return
        }*/
    }
    
    private func checkCameraPermissions(){
        
        switch AVCaptureDevice.authorizationStatus(for: .video){
            
        case .notDetermined:
            AVCaptureDevice.requestAccess(for: .video, completionHandler: { [weak self] granted in
            
                guard granted else {
                    return
                }
                
                DispatchQueue.main.async {
                    
                    self?.setUpCamera()
                }
                
            })
        case .restricted:
            break
        case .denied:
            break
        case .authorized:
            setUpCamera()
        @unknown default:
            break
        }
    }
    
    private func setUpCamera(){
        
        let session = AVCaptureSession()
        
        if let device = AVCaptureDevice.default(for: .video){
            
            do {
                let input = try AVCaptureDeviceInput(device: device)
                if session.canAddInput(input){
                    session.addInput(input)
                }
                
                if session.canAddOutput(output){
                    session.addOutput(output)
                }
                
                previewLayer.videoGravity = .resizeAspectFill
                previewLayer.session = session
                
                session.startRunning()
                self.session = session
                
                print("Llega hasta aqui!!")
                
            } catch {
                print(error)
            }
        }
    }
    
    func changeCamera(){
        
        // 1. Ensure the session is running and has an existing input
        guard let captureSession = self.session, self.session!.isRunning else { return }
        
        guard let currentInput = captureSession.inputs.first as? AVCaptureDeviceInput else { return }
        
        // 2. Start the session configuration block
          captureSession.beginConfiguration()
          defer {
              captureSession.commitConfiguration()
          }
        
        // 3. Determine the new camera position
         let currentPosition = currentInput.device.position
         let preferredPosition: AVCaptureDevice.Position = (currentPosition == .back) ? .front : .back
         
        // 4. Discover and select the new camera device
         guard let videoDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: preferredPosition) else {
             print("Could not find camera at position: \(preferredPosition)")
             return
         }
        
        // 5. Create a new device input
           do {
               let newVideoInput = try AVCaptureDeviceInput(device: videoDevice)
               
               // 6. Swap the inputs safely
               captureSession.removeInput(currentInput)
               
               if captureSession.canAddInput(newVideoInput) {
                   captureSession.addInput(newVideoInput)
               } else {
                   // Rollback to the previous input if the new one fails
                   captureSession.addInput(currentInput)
                   print("Failed to add new camera input to the session")
               }
           } catch {
               // Rollback to the previous input if creation fails
               captureSession.addInput(currentInput)
               print("Error creating capture device input: \(error)")
           }
        
        print("Change front and rear camera!!")
    }
    
    func toggleMovieRecording(){
        
        output.capturePhoto(with: AVCapturePhotoSettings(), delegate: self)
    
    }
    
    func saveToPhotosUsingPhotoKit(image: UIImage){
        
        PHPhotoLibrary.shared().performChanges{
            // Create a creation request from your UIImage object
            
            PHAssetChangeRequest.creationRequestForAsset(from: image)
        } completionHandler: {success, error in
            
            if success {
                print("Successfully saved image via PhotoKit.")
            } else if let error = error {
                print("Error saving image: \(error.localizedDescription)")
            }
        }
    }
  
    @IBAction func recordBtnPressed(_ sender: UIButton) {
        
        shouldEnableCameraUI(enable: true)
        toggleMovieRecording()
        
    }
    
    @IBAction func changeCameraBtnPressed(_ sender: UIButton) {
        
        shouldEnableRecordUI(enable: true)
        changeCamera()
    }
    
}

extension CameraVC: AVCapturePhotoCaptureDelegate {
    
    func photoOutput(_ output: AVCapturePhotoOutput, didFinishProcessingPhoto photo: AVCapturePhoto, error: (any Error)?) {
        
        guard let data = photo.fileDataRepresentation() else {
            return
        }
        
        guard let image = UIImage(data: data) else {
            return
        }
        
        let imageView = UIImageView(image: image)
        imageView.contentMode = .scaleAspectFit
        imageView.frame = imagePreview.bounds
        imagePreview.addSubview(imageView)
        
        saveToPhotosUsingPhotoKit(image: image)
    }
}

extension CameraVC: CameraVCDelegate {
    
    func shouldEnableRecordUI(enable: Bool) {
        cameraBtn.isEnabled = enable
        print("Should enable camera UI: \(enable)")
    }
    
    func shouldEnableCameraUI(enable: Bool) {
        recordBtn.isEnabled = enable
        print("Should enable record UI: \(enable)")
    }
    
    func canStartRecording() {
        print("Recording has started")
    }
    
    func recordingHasStarted() {
        print("Can start recording")
    }
    
}



