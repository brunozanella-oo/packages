#import "include/camera_avfoundation/SYLTorchHelper.h"
#import <AVFoundation/AVFoundation.h>

@implementation SYLTorchHelper

+ (nullable NSString *)setRearTorchEnabled:(BOOL)enabled {
    AVCaptureDevice *device = nil;
    BOOL locked = NO;

    @try {
        device = [AVCaptureDevice
            defaultDeviceWithDeviceType:AVCaptureDeviceTypeBuiltInWideAngleCamera
            mediaType:AVMediaTypeVideo
            position:AVCaptureDevicePositionBack];

        if (device == nil || !device.hasTorch) {
            return @"Rear torch device not found";
        }

        NSError *error = nil;

        if (![device lockForConfiguration:&error]) {
            return error.localizedDescription
                ?: @"Unable to lock rear torch device";
        }

        locked = YES;

        AVCaptureTorchMode desiredMode =
            enabled ? AVCaptureTorchModeOn : AVCaptureTorchModeOff;

        if (device.torchMode == desiredMode) {
            return nil;
        }

        if (![device isTorchModeSupported:desiredMode]) {
            return @"Requested torch mode is not supported";
        }

        if (enabled && !device.isTorchAvailable) {
            return @"Rear torch currently unavailable";
        }

        device.torchMode = desiredMode;

        return nil;

    } @catch (NSException *exception) {
        NSLog(@"SavesYourLife: Torch exception: %@", exception);

        return exception.reason ?: exception.name;

    } @finally {
        if (locked && device != nil) {
            @try {
                [device unlockForConfiguration];
            } @catch (NSException *exception) {
                NSLog(@"SavesYourLife: Torch unlock exception: %@",
                      exception);
            }
        }
    }
}

@end
