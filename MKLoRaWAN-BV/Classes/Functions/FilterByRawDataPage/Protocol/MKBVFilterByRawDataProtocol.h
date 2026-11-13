//
//  MKBVFilterByRawDataProtocol.h
//  MKLoRaWAN-BV
//
//  Created by aa on 2026/11/13.
//

#import "MKFilterByRawDataProtocol.h"

NS_ASSUME_NONNULL_BEGIN

/// BV 模块 FilterByRawData 页面 Protocol，继承基础库 MKFilterByRawDataProtocol。
/// BV 硬件特有的扩展可以在这里追加。
@protocol MKBVFilterByRawDataProtocol <MKFilterByRawDataProtocol>

@end

NS_ASSUME_NONNULL_END
