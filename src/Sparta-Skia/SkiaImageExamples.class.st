Class {
	#name : #SkiaImageExamples,
	#superclass : #SkiaExternalObjectExamples,
	#category : #'Sparta-Skia-Examples'
}

{ #category : #examples }
SkiaImageExamples >> fromBufferSurvivesScavengeBetweenNativeCalls [
	"The buffer is not copied, so it must be pinned while the array is used. Otherwise a scavenge between creating the array and decoding it moves the buffer, and the decoder reads stale memory"

	<gtExample>
	<return: #SkiaImage>
	| aBuffer aHandle |
	aBuffer := self pngBytes.
	aHandle := SkiaImage ffiLibrary
			newArrayU8FromByteArray: aBuffer
			during: [ :anArrayU8 | 
				Smalltalk garbageCollectMost.
				SkiaImage
					primFromBuffer: anArrayU8
					start: 0
					end: aBuffer size - 1 ].

	self assert: aHandle isNull not.
	^ SkiaImage fromNativeHandle: aHandle
]

{ #category : #'instance creation' }
SkiaImageExamples >> fromEmptyForm [
	<gtExample>
	<return: #SkiaImage>
	| aForm aSkiaImage |
	aForm := Form extent: 0 @ 0 depth: 32.
	aForm fillColor: Color red.

	aSkiaImage := SkiaImage fromForm: aForm.

	self assert: aSkiaImage extent equals: 0 @ 0.
	self assert: aSkiaImage isAlphaOnly not.
	self assert: aSkiaImage isOpaque not.
	self assert: aSkiaImage isTextureBackend not.
	self assert: aSkiaImage asForm bits asByteArray equals: #[].

	^ aSkiaImage
]

{ #category : #examples }
SkiaImageExamples >> fromFormSurvivesScavengeBetweenNativeCalls [
	"The bitmap is not copied, so it must be pinned while the array is used. Otherwise a scavenge between creating the array and reading the pixels moves the bitmap, and the pixels are read from stale memory"

	<gtExample>
	<return: #SkiaImage>
	| aForm theBits aHandle aSkiaImage |
	aForm := Form extent: 2 @ 2 depth: 32.
	aForm fillColor: Color red.
	theBits := aForm bits copy.
	aHandle := SkiaImage ffiLibrary
			newArrayU8FromBitmap: theBits
			during: [ :anArrayU8 | 
				Smalltalk garbageCollectMost.
				SkiaImage
					primFromPixels: anArrayU8
					width: 2
					height: 2
					rowBytes: 2 * 4
					colorType: SkiaColorType BGRA8888 ].

	self assert: aHandle isNull not.
	aSkiaImage := SkiaImage fromNativeHandle: aHandle.
	self assert: aSkiaImage asForm bits asByteArray equals: aForm bits asByteArray.
	^ aSkiaImage
]

{ #category : #'instance creation' }
SkiaImageExamples >> fromForm_1x1 [
	<gtExample>
	<return: #SkiaImage>
	| aForm aSkiaImage |
	aForm := Form extent: 1 @ 1 depth: 32.
	aForm fillColor: Color red.

	aSkiaImage := SkiaImage fromForm: aForm.

	self assert: aSkiaImage extent equals: 1 @ 1.
	self assert: aSkiaImage asForm bits asByteArray equals: aForm bits asByteArray.

	^ aSkiaImage
]

{ #category : #'instance creation' }
SkiaImageExamples >> fromForm_2x2 [
	<gtExample>
	<return: #SkiaImage>
	| aForm aSkiaImage |
	aForm := Form extent: 2 @ 2 depth: 32.
	aForm fillColor: Color red.

	aSkiaImage := SkiaImage fromForm: aForm.

	self assert: aSkiaImage extent equals: 2 @ 2.
	self assert: aSkiaImage asForm bits asByteArray equals: aForm bits asByteArray.

	^ aSkiaImage
]

{ #category : #'instance creation' }
SkiaImageExamples >> fromForm_50x50 [
	<gtExample>
	<return: #SkiaImage>
	| aForm aSkiaImage |
	aForm := Form extent: 50 @ 50 depth: 32.
	aForm fillColor: Color red.

	aSkiaImage := SkiaImage fromForm: aForm.

	self assert: aSkiaImage extent equals: 50 @ 50.
	self assert: aSkiaImage asForm bits asByteArray equals: aForm bits asByteArray.

	^ aSkiaImage
]

{ #category : #examples }
SkiaImageExamples >> pngBytes [
	"Answer new encoded bytes of a small image. A new array is young, so a scavenge moves it unless it is pinned"

	| aForm |
	aForm := Form extent: 4 @ 4 depth: 32.
	aForm fillColor: Color red.
	^ ByteArray
		streamContents: [ :aStream | PNGReadWriter putForm: aForm onStream: aStream ]
]

{ #category : #'examples - null ptr' }
SkiaImageExamples >> release [
	<gtExample>
	<return: #SkiaImage>
	| aSkiaImage |
	aSkiaImage := self fromForm_1x1.
	aSkiaImage release.

	self assert: aSkiaImage extent equals: 0 @ 0.
	self assert: aSkiaImage isAlphaOnly not.
	self assert: aSkiaImage isOpaque not.
	self assert: aSkiaImage isTextureBackend not.
	self assert: aSkiaImage asForm bits asByteArray equals: #[].

	^ aSkiaImage
]
