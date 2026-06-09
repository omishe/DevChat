//
//  CameraVCDelegate.swift
//  DevChat
//
//  Created by Omishe Hernandez on 07/06/26.
//

import Foundation

protocol CameraVCDelegate {
    func shouldEnableRecordUI(enable: Bool)
    func shouldEnableCameraUI(enable: Bool)
    func canStartRecording()
    func recordingHasStarted()
}
