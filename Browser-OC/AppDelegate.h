//
//  AppDelegate.h
//  Browser-OC
//
//  Created by Daniel dos santos Araújo on 4/12/26.
//

#import <Cocoa/Cocoa.h>
#import <WebKit/WebKit.h>

@interface AppDelegate : NSObject <NSApplicationDelegate, NSTextFieldDelegate, WKNavigationDelegate>

@property (strong) NSWindow *window;
@property (strong) WKWebView *webView;
@property (strong) NSTextField *urlField;
@property (strong) NSProgressIndicator *progressIndicator;

@end

