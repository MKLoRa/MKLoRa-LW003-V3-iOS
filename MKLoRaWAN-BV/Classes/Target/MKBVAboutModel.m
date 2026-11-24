//
//  MKBVAboutModel.m
//  MKLoRaWAN-BV_Example
//
//  Created by aa on 2026/11/24.
//  Copyright © 2026 aadyx2007@163.com. All rights reserved.
//

#import "MKBVAboutModel.h"

#import "MKMacroDefines.h"

@implementation MKBVAboutModel

- (instancetype)init {
    if (self = [super init]) {
        self.appName = @"LW003";
        self.appVersionLabel = [@"APP Version:" stringByAppendingString:kAppVersion];
        self.firmwareLabel = @"FW Version:3.0";
    }
    return self;
}

- (UIImage *)aboutIcon {
    return LOADICON(@"MKLoRaWAN-BV", @"MKBVAboutModel", @"bv_aboutIcon.png");
}

- (UIImage *)bottomIcon {
    return LOADICON(@"MKLoRaWAN-BV", @"MKBVAboutModel", @"bv_aboutBottomIcon.png");
}

@end
