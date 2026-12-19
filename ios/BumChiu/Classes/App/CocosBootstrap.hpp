#pragma once

namespace bumchiu {

// hostView is an unretained UIKit view pointer supplied by the view
// controller.  The bootstrapper attaches Cocos' EAGL view to it before the
// display link starts, which keeps the EAGL view alive for the lifetime of the
// controller.
void bootstrapCocos2d(void* hostView = nullptr);

}  // namespace bumchiu
