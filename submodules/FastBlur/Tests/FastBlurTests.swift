import XCTest
@testable import FastBlur

// Expected buffers: the removed C (FastBlur.m @e1544f03f7) run on the same 20×18 BGRA input, row stride 88 (8 bytes
// of padding that must stay untouched). The input is the LCG below with the 4th byte opaque.
final class FastBlurTests: XCTestCase {
    private let width = 20
    private let height = 18
    private let stride = 88

    private func input() -> [UInt8] {
        var x: UInt32 = 7
        var bytes = [UInt8](repeating: 0, count: stride * height)
        for i in 0 ..< bytes.count {
            x = x &* 1103515245 &+ 12345
            bytes[i] = UInt8(truncatingIfNeeded: x >> 16)
        }
        for y in 0 ..< height {
            for i in 0 ..< width {
                bytes[y * stride + i * 4 + 3] = 255
            }
        }
        return bytes
    }

    private func hex(_ joined: String) -> [UInt8] {
        var result: [UInt8] = []
        var index = joined.startIndex
        while index < joined.endIndex {
            let next = joined.index(index, offsetBy: 2)
            result.append(UInt8(joined[index ..< next], radix: 16)!)
            index = next
        }
        return result
    }

    /// The visible pixels (padding stripped) of a strided buffer.
    private func visible(_ bytes: [UInt8]) -> [UInt8] {
        var result: [UInt8] = []
        for y in 0 ..< height {
            result.append(contentsOf: bytes[(y * stride) ..< (y * stride + width * 4)])
        }
        return result
    }

    private func run(_ body: (Int32, Int32, Int32, UnsafeMutableRawPointer) -> Void) -> [UInt8] {
        var bytes = input()
        bytes.withUnsafeMutableBytes { buffer in
            body(Int32(width), Int32(height), Int32(stride), buffer.baseAddress!)
        }
        return bytes
    }

    private func assertPaddingUntouched(_ bytes: [UInt8], file: StaticString = #filePath, line: UInt = #line) {
        let original = input()
        for y in 0 ..< height {
            for i in (width * 4) ..< stride {
                XCTAssertEqual(bytes[y * stride + i], original[y * stride + i], file: file, line: line)
            }
        }
    }

    private func maxDifference(_ a: [UInt8], _ b: [UInt8]) -> Int {
        XCTAssertEqual(a.count, b.count)
        var result = 0
        for i in 0 ..< a.count {
            result = max(result, abs(Int(a[i]) - Int(b[i])))
        }
        return result
    }

    func testInputMatchesTheReferenceRun() {
        XCTAssertEqual(visible(input()), hex(Self.input))
    }

    func testImageFastBlurIsTheCTriangleFilterExactly() {
        let output = run(imageFastBlur)
        XCTAssertEqual(maxDifference(visible(output), hex(Self.fast)), 0)
        XCTAssertEqual(visible(output), hex(Self.fast))
        assertPaddingUntouched(output)
    }

    func testFastBlurMoreIsTheCTriangleFilterExactly() {
        let output = run(telegramFastBlurMore)
        XCTAssertEqual(visible(output), hex(Self.more))
        assertPaddingUntouched(output)
    }

    /// FastBlur.m@4586e98de3 get_colors takes three bytes: the 4th (alpha) is never written.
    func testTriangleBlursLeaveAlphaAsItWas() {
        var bytes = input()
        for y in 0 ..< height {
            for i in 0 ..< width {
                bytes[y * stride + i * 4 + 3] = UInt8((y * 31 + i * 7) % 256)
            }
        }
        let original = bytes
        bytes.withUnsafeMutableBytes { buffer in
            imageFastBlur(Int32(width), Int32(height), Int32(stride), buffer.baseAddress!)
            telegramFastBlurMore(Int32(width), Int32(height), Int32(stride), buffer.baseAddress!)
        }
        for y in 0 ..< height {
            for i in 0 ..< width {
                XCTAssertEqual(bytes[y * stride + i * 4 + 3], original[y * stride + i * 4 + 3])
            }
        }
        // The colour bytes do not depend on alpha: the same as the opaque reference run.
        var opaque = run(imageFastBlur)
        opaque.withUnsafeMutableBytes { buffer in
            telegramFastBlurMore(Int32(width), Int32(height), Int32(stride), buffer.baseAddress!)
        }
        for y in 0 ..< height {
            for i in 0 ..< width {
                for c in 0 ..< 3 {
                    XCTAssertEqual(bytes[y * stride + i * 4 + c], opaque[y * stride + i * 4 + c])
                }
            }
        }
    }

    /// ApplyScreenshotEffect.m@4586e98de3: the context is image.size at the screen's scale and the box size is
    /// floor(10 * scale * 3 * sqrt(2π) / 4 + 0.5), forced odd.
    func testScreenshotEffectUsesTheScreenScale() {
        XCTAssertEqual(screenshotEffectPixelSize(width: 100.0, height: 50.5, screenScale: 3.0).width, 300)
        XCTAssertEqual(screenshotEffectPixelSize(width: 100.0, height: 50.5, screenScale: 3.0).height, 152)
        XCTAssertEqual(screenshotEffectPixelSize(width: 100.0, height: 50.0, screenScale: 2.0).width, 200)
        XCTAssertEqual(screenshotEffectBoxSize(blurRadius: 10.0, screenScale: 3.0), 57)
        XCTAssertEqual(screenshotEffectBoxSize(blurRadius: 10.0, screenScale: 2.0), 39)
        XCTAssertEqual(screenshotEffectBoxSize(blurRadius: 10.0, screenScale: 1.0), 19)
    }

    func testStickerAlphaBlurIsExact() {
        let output = run(stickerThumbnailAlphaBlur)
        XCTAssertEqual(visible(output), hex(Self.sticker))
    }

    func testBrightenIsExact() {
        let output = run(telegramBrightenImage)
        XCTAssertEqual(visible(output), hex(Self.brighten))
        assertPaddingUntouched(output)
    }

    func testImagesNotWiderThanTheKernelStayAsTheyAre() {
        var bytes = [UInt8](repeating: 0, count: 7 * 4 * 7)
        for i in 0 ..< bytes.count {
            bytes[i] = UInt8(i % 251)
        }
        let original = bytes
        bytes.withUnsafeMutableBytes { buffer in
            imageFastBlur(7, 7, 28, buffer.baseAddress!)
            telegramFastBlurMore(7, 7, 28, buffer.baseAddress!)
        }
        XCTAssertEqual(bytes, original)
    }

    static let input = [
        "6c4e74ff132522ff31a1cdffbe12edff6966cefffc23d7ff8d2097ff6a0695ffc28ad4ff136828ff571e3cffee6e5eff4a9111ff5d3b51ffc253a4ff",
        "ad6ee5ff9411d0ff9aa34cffc0347cffcaf084ff04f92eff299955ff7999beffc01066ff0299e5ff6cd235fffb8f44ffeee23bffeccc8cfff5bfbeff",
        "0bdbf8ff9ce54fffb607cfffe94a4bfffbd4e5ff4fe15cff128218ff2b18f7ffdf8fd5ff475bdeff8be654ff8a9d0fff0ed42affe0dcd8ff906eadff",
        "d9abeaffd3da88ffdbe003ff427eebffb84d2cff777b18ff2f4339ffb42ed9ff6a0b4dff6caf06ff7f6d55ffb95401fff12b8bffe52d3cff2e85f3ff",
        "d66c65ff5f716cff8820efff4c6e04fff2a3ecfff6d9dcffb83489ffe7de76ffabc9fdff95241fff479a0bffe24d6fff349582ff9f79ceffc7e9beff",
        "03c1ecff817e27ff37be45ff8d7aafffcb02a5ffaa61a7ff7e9517fff14439ff5d77b9fff37731ff1fc37dffbacebefff2792afff9539aff7092d1ff",
        "92d18dff208750ff104bebfff5cacfff2d8413ffcc4945ff4c77f0fff1f0f1fffddd7aff9826e3ff3695aeffe844c7ff3a8402ff18e750ffca2259ff",
        "dd8c4bffd35465ff8a8542ff6cbbe6ff5ca38aff5b3427fffeafc4ff905780ff06f05fffa7fad4ff78aa12ff69ad13ff409c65ff493db7ffba7f27ff",
        "9355dbff49f5bdffc3238dffae6830ff9a590bff669150ff6a710bff6797ebff2f1fd1ff149c1aff12d4adffbc3fc3ffe73e79ff181c17ffaec51eff",
        "cf4813ff130e0efff3d801fff07ac9ff8359f7ff4beadaff7bd948ffd7dbeafffce14bfff3cb3bff1aeea2ffd44708fff07ce0ffda9697ff848061ff",
        "123fbeff48efceffb3815aff9a369effa4dad8ff46c191fff283aeff017636ff5cf0e0ffee3964ffcf1723ff035f41ff2d6776ff0bf49fff4fa7aaff",
        "07f9e4ffcef800ffb4bfe6ffeeb641ff3e8ec7ff21fb47ffba3074ff811c73ffab6626ff582936ff7f6fe3ff996f8bff1087fbff66f879ff26638dff",
        "ff9e7aff92b38fff68fa58ff9180b6ff961464ff66c5c3ff042063fff22651ff5c0f23ff05c1c4fff20f00ffd8b2ceff470861ff938eedff851f3aff",
        "c6eaeaff073489fff1d359ffd066dbffff551dffa6bb6fff853aa4ff98c504ff6e1f26ff9ab741ff1ca17aff8e58eeff13357dffffae5cff465059ff",
        "a67aedff94df04ffe8b98bff47cebdff54242eff968394ff27af58ff2262e1ffca0b9bff7a49c9fffca8dfff6518feffb775bcff30a912ff9c3066ff",
        "39964fff6db428ff2aaa56ff1d9b59ff9a2c95ff47badeff8a5dc6ffb3a1a6ffe9ff6dffd61d2bff12ca5cff50b7f5ff4bf630ff6e3418ff46b7d4ff",
        "221771ff68aaa8ff2db30aff90b0a7ffc59dc1ff7ced13ff1346e5ff7a00d1ffea5c53ff458412ff4b46f0ff8390d3ffe4ab31ff46385eff8beb95ff",
        "8c09c8ffc5a227ffc18f72ff442affff3ad08affa9bb1affef0db6ff4da247fff302a1ffae1590ffcea6a6ffd89ac7fff0ed71ff0570ccffba4475ff",
        "18140afff41675ff21c1f9ff564cfeffdeea9cff02c6e9ff36c003ff06e5dcffbeb1c8ffdc04c8ff0bc099ff0695ccffd56417ffea2ac3ffd82fdaff",
        "c20271ff8538b8ffa5e3c3fff8d415ff1591f1ff7a1561ff7f4a03fffe4796ffc04948ffa673bdff9c45dfff3dde68ff46f231ffbc8938ffdd7d72ff",
        "304efcffe75698ff7296ebffb2ef62ff3579f4ff1cfaeaffcd2571ff5e92e1ffbc81cbff9f4ec5ff2eb4f4ff71c25eff7b9dedff53fb42ffa65a3fff",
        "2f0453ffe2c484ffdb653eff0aefddff9ba1fcffeb0a19ff779f53ff39cf7effb5d3dbff9d01fdff47c614ffcf61f7ff0c64f3ff34ec55ff4d9bb9ff",
        "5b5a11ff43d074ff81a1acff8e677eff0e71b7ffbd3efbff18b74dffcb305dffdd1d95ff9d94e2ff7b9515ffc77a44ff2f2558ff079618ff5ad063ff",
        "dd57fcff966a18ff4c00a9ffad8568ff4251a5ff13ecceff1904c1ff682ad1ff19509afff90385fff3681aff3df809ff45fbf6ff5ac608ff1bb430ff"
    ].joined()

    static let fast = [
        "597668ff586f77ff676c92ff7e61a5ff8e5facffa360adffa5619cff9a678cff946d81ff836e6dff7d6b63ff85695fff866763ff8d6373ff936782ff",
        "92668cff96668eff9a718fff9e7c91ffa09297ff628a63ff637f6fff6f7a87ff827397ff92759effa67a9fffad7c92ffa78286ff9f827fff8e7d73ff",
        "83776dff86716cff876d70ff8c6d77ff8f727fff8d7284ff8f7087ff91728fff957399ff937ba5ff729165ff72886cff7a847dff89808bff9a8492ff",
        "aa8b95ffb38d8cffad9082ffa28c7dff918274ff847a71ff827473ff827376ff857679ff887d7bff887d7bff8b797cff8e7488ff926d96ff8f6ba6ff",
        "7f8a71ff7f8370ff848177ff8e827eff9e8782ffaa9088ffb19285ffab9480ff9e8f7fff8f8578ff827f77ff807a7aff7f7b7dff81807cff838879ff",
        "828976ff868476ff8c7b84ff926c94ff9360a5ff848982ff888578ff8c8473ff938771ffa08a72ffa69179ffaa917cffa5917eff978d83ff898580ff",
        "7d8180ff7b7f83ff7b8081ff7d867cff808d75ff828e71ff868a73ff8e8280ff967191ff9960a0ff82838eff86847fff8a8674ff8f8b6cff9a8c69ff",
        "9e9071ffa08e77ff998d7eff8b8a85ff808383ff778083ff797f83ff7b807eff7d8578ff808d71ff7f8e6cff828c6fff8a867aff927789ff986793ff",
        "858494ff878885ff898c79ff8b906bff918f67ff92906dff948b72ff8d887dff828686ff798286ff747f87ff797c84ff7e7b7dff807c77ff838470ff",
        "81886eff828972ff89877cff927b89ff9a6b8fff888f8dff879381ff859878ff859a6eff88976bff899470ff8c8c72ff89867dff828583ff7b8185ff",
        "777e87ff7c7c83ff81787eff83787aff837d76ff7f8378ff7f857cff848583ff8d7c8aff966c8aff948b83ff898f7dff7f9679ff799972ff799771ff",
        "7b9574ff808c74ff80867bff7e847eff7b8080ff7c7e83ff82797fff86757dff87747aff827879ff7c807fff788283ff7b8287ff837c8cff8a6f89ff",
        "9d8b81ff8e8d7dff819478ff779474ff739074ff738e75ff758276ff787c79ff7a7b7aff7c797dff817b82ff877a80ff8a7780ff8a777fff83797eff",
        "7c7f85ff788189ff7c818bff837b8fff89718bff9d887dff8f857bff828b74ff798a73ff748975ff728976ff737f79ff75797bff79787bff7d757eff",
        "837b84ff8a7e83ff8c7f85ff898285ff808282ff768589ff71868bff73828fff7a7b94ff7f7394ff958182ff8c7c81ff847f78ff7f7d77ff7c7c79ff",
        "788178ff757b7cff73787dff75767cff797280ff807585ff8b7a86ff8e7e88ff8b8387ff838883ff768b86ff708d87ff718a8bff768293ff7b7d97ff",
        "807f85ff847a86ff877b7eff8a787fff897783ff857c83ff807888ff7b7687ff797384ff7b6e85ff7e7188ff877788ff8b7e8cff89848aff848c85ff",
        "788e87ff739185ff768f8aff7b8794ff82829cff7a7b82ff837587ff8a7685ff92728aff947391ff907b91ff8c7b96ff827d93ff7c7a8bff7a738aff",
        "787188ff817587ff857b8eff84838dff818c8aff768f8aff739485ff78938cff808a97ff8c83a3ff717880ff7d7687ff86778aff917392ff94719bff",
        "92779aff8f799eff837d9bff7c7d91ff767790ff72748aff7a7487ff80748eff827a8bff838389ff7b8987ff799380ff7e9585ff86918fff908c9aff",
        "747375ff7d767eff807b86ff897b90ff8a789dff8b7aa0ff8b77a2ff807aa2ff787d98ff6e7997ff677992ff6d778eff747292ff79758aff807a85ff",
        "7f8180ff7d8f7aff809581ff83968aff889496ff7f725dff7e7769ff7a7b78ff7e7e84ff807994ff837899ff84749bff78759eff6e7b97ff627999ff",
        "597a97ff5f7395ff6a6a97ff736b8bff7f6f84ff827d7aff7c9072ff7b9977ff789e7bff779d85ff7d7547ff787954ff6f7b65ff708171ff747c84ff",
        "7c768dff806d8fff756b96ff6a7195ff59739dff4d75a2ff5269a1ff615c9eff705d8bff83637eff887b6eff7c9665ff72a669ff64ae65ff58ae6aff"
    ].joined()

    static let more = [
        "716e7eff756c83ff7b6b89ff81698dff86688eff8a678dff8c668aff8d6786ff8d6983ff8b697eff8a6979ff8a6a77ff8a6b77ff8b6d79ff8e717dff",
        "927582ff957885ff9a7e8aff9f848fffa18c93ff74787cff787680ff7e7585ff837388ff88728aff8c7189ff8e7086ff8f7084ff8e7282ff8c717eff",
        "8a717aff8a7178ff8a7178ff8a727aff8c747eff8e7682ff917786ff957b8bff997f91ff9a8495ff7a7e7cff7e7d7fff827c83ff877a85ff8b7a86ff",
        "8e7986ff8f7884ff907782ff8f7881ff8c767dff8a767aff8a7578ff887479ff89757bff8a767eff8c7781ff8e7785ff92798aff967a90ff977c95ff",
        "80827dff82817eff868081ff897f82ff8c7f83ff8e7e83ff8f7d81ff907c80ff8e7c80ff8b7b7dff897a7bff88797aff87797bff87787cff88797fff",
        "8a7981ff8c7785ff90778aff94768fff957694ff84857fff86857fff88847fff8a847fff8c837fff8d837fff8e817fff8e807eff8d807fff8a7f7dff",
        "877e7cff877d7bff867c7cff867c7dff877b7fff887a81ff8a7885ff8e7789ff91758fff937293ff868781ff87877fff88877eff89877dff8b867dff",
        "8b867dff8c847cff8c837dff8a827dff87817dff85807cff857f7cff847e7dff847e7dff857d7fff867c81ff877a83ff8b7888ff8e748cff8f7190ff",
        "8a8981ff8a897fff8a897dff89897cff8a897bff89887cff89867bff89847cff88837dff85827dff83817dff84807dff837f7eff837e7eff837e80ff",
        "847c81ff867a84ff887888ff8b748cff8d6f90ff8c8b81ff8b8b7fff8a8b7dff898a7cff898a7bff88897bff88877bff88857cff86847dff84827eff",
        "82817eff83817fff827f80ff827f80ff827f81ff837d83ff847b85ff877988ff8a748cff8c6f8fff8d8882ff8b8980ff8a897eff88897cff87887cff",
        "85887cff85867dff85847dff84837eff83817fff81807fff828080ff827f81ff827f81ff827f82ff827e84ff837c86ff857a89ff88768cff8a718fff",
        "8e8583ff8c8681ff8a867fff88867eff86857eff84847eff83827eff83817fff82807fff817f80ff807e81ff817f81ff817f82ff817f83ff817f84ff",
        "827f85ff837e87ff867c8aff89788dff8b748fff8c8382ff8a8381ff88847fff86837fff84827fff828280ff818081ff817f81ff807e82ff7f7e82ff",
        "7e7e83ff7f7f84ff807f84ff808084ff808085ff808087ff818089ff837f8bff867b8eff887891ff8a8181ff888180ff86827fff848180ff828081ff",
        "808082ff7f7e83ff7f7d83ff7e7d84ff7d7c85ff7c7c85ff7d7d85ff7e7e85ff7e7f85ff7f8086ff7f8187ff7f8289ff81828bff83808eff847e91ff",
        "867f7cff857f7dff847f7eff827f80ff817e82ff7f7d84ff7e7c85ff7e7b86ff7d7a87ff7c7a87ff7b7a88ff7c7b87ff7c7d87ff7d7e87ff7d8087ff",
        "7d8287ff7d8488ff7f848aff80838dff81828fff847e76ff847d7aff837d7cff827d7fff807c82ff7f7b85ff7e7a88ff7d7889ff7c788aff7a778bff",
        "79788aff7a798aff7a7b89ff7a7d88ff7b7f88ff7b8287ff7b8588ff7c8789ff7e868bff7f868dff807c71ff817c76ff807b79ff807b7eff7f7a82ff",
        "7e7986ff7c7889ff7b768bff7a758cff78758dff77768dff77778cff78798aff787c88ff7a7f87ff798385ff798785ff7a8a85ff7b8b86ff7b8b88ff",
        "7e7a6bff7f7a70ff7e7975ff7d797bff7c7881ff7b7786ff79768aff77748dff76738fff74738fff73748fff73758dff74778bff757b88ff777e86ff",
        "768483ff758981ff758d81ff758f81ff749182ff7d7a61ff7e7968ff7c786eff7b7875ff7a777dff797684ff767489ff74718dff73708fff707091ff",
        "6f7191ff70728fff71758cff717988ff737d84ff738480ff718b7dff70907cff6f937aff6d967aff7a7b57ff7b795fff797866ff78786fff777678ff",
        "767481ff737187ff706e8dff706d90ff6d6d92ff6c6e92ff6c6e90ff6d718dff6d7687ff707c82ff6f847cff6c8d77ff6a9374ff679871ff639c6fff"
    ].joined()

    static let sticker = [
        "3a734fff3a7b73ff615494ff6f62caff9b4dbdff975ea6ffb15186ffb3678fff977c84ff798186ff7a7d65ff7f7261ff996853ff9a6073ffa57195ff",
        "996eacff796b9aff8d5590ff9f8296ffad9a9fff4ea246ff469f5bff6e7d7dff747fb2ff9f73b9ff9f82a3ffc28d77ffb99280ffa79077ff818785ff",
        "7b805dff7a6c6fff915364ff9e5a77ff987673ff8f7f73ff82657aff9f4e79ff9c68a2ff8e82b1ff6eb14aff649c65ff73826fff80829fffa198a3ff",
        "b2a0a5ffd4bb72ffc9b480ffc1a777ff8b9483ff868258ff747778ff955781ffa37295ff8d9685ff7aa564ff627d68ff8c656bff8b58aaff8955beff",
        "9c8f5eff8d825dff7f8363ff9d8085ffa89ea0ffbda1a7ffc4b586ffc3a18dffb48979ff8d807aff79724fff637370ff766293ff7b7f8fff858b7aff",
        "788a62ff8c837cffac8479ffad73a0ff9e52b5ff947387ff936677ff787264ff927069ff999476ffc48688ffbc9877ffbf8f8fffa6908aff848986ff",
        "827f6aff737c77ff7e8c9aff73a59eff80b38bff74a374ff6fa073ff7e9c84ff988193ffac5295ff827daaff907282ff878067ff9a674aff8a8352ff",
        "a27d51ff958f67ff9a7b8aff7b8291ff628a93ff6a9285ff7c7791ff7f778eff758d77ff84984dff7c8547ff8e8950ff92937dffb08d97ffa765aaff",
        "6da3bbff829aa1ff96a474ffa98d52ff9b9d4bffa47c42ff97856bff9a7489ff7a8899ff537f8bff628b8cff857895ff8b7887ff8a8d77ff799e66ff",
        "8d9e5eff778a3dff78896cff8d8480ffa86c99ff758a8dff788c8fff79a57aff989a71ff74b96eff7ea951ff83aa83ffac8c7eff8a8ba0ff579283ff",
        "51918dff757a8eff945476ff925f5eff837165ff8a7971ff787a72ff7b9483ff7a9395ff8b7aa9ff969372ff82a47aff74b87eff8aad84ff71ba94ff",
        "729e71ff879a88ffb57563ff9d818eff747f70ff6b8c8eff7f6b79ff93678cff895476ff8b7d98ff837d9aff7590a1ff76969cff849088ffa3777bff",
        "ab7765ff878b5eff5e8f6bff6a9367ff57998cff619587ff678c92ff99716bff81777cff81826dff7d8b7cff9e766dff987c7fff7d576cff827389ff",
        "6d667eff6b8cabff6f7f9eff87769fff956189ffc08fa4ffa69590ff7d8078ff867f57ff6a7964ff647674ff537776ff686562ff656669ff786d7bff",
        "867e91ffa3828dff9fa195ff987578ff8b8d80ff677779ff5eaa91ff6f7e89ff927686ff9d5e8eff8a70a4ff827d89ff717d70ff848c57ff719259ff",
        "6e8e79ff4a7b7fff6c6d84ff6e6468ff7d7587ff727a98ff9897a3ff9fa681ffa1946dff7c8177ff768175ff679685ff6f7c85ff687598ff6273abff",
        "966b94ff867489ff847087ff8d7375ff967d75ff8c8382ff7e987fff71828bff787077ff5e627eff79578eff7d76a2ff9582a1ff9c9d8dff7d9094ff",
        "76a081ff55ae85ff6c9e80ff6e8f9dff7676afff567e7eff64836aff916e83ffab6283ffc05e99ffa465a3ff9e809fff9a81a0ff8f8885ff6d6173ff",
        "6f4d75ff8a577dff986285ff9a8897ff8276aeff7ea090ff62a384ff72ac74ff879196ffa0729dff68819cff7b7c90ffab6993ffa7629affaa63afff",
        "9e5fb3ffa58eabffa692a2ff9196a8ff6f6b94ff74597cff796885ff8b7b8aff938ca0ff7c7b95ff7a9384ff5da17bff72c174ff8e9d99ffb07eb3ff",
        "696a90ff737e8bff949594ff9c7cb3ff927bb1ff8c5ab5ff7b7cafff918aa8ff719fb1ff708a8fff5b7f85ff77807eff899073ff8d7e8cff80628cff",
        "757591ff857d77ff889b69ffa08988ffa58db3ff975d64ff826f75ff7e9779ff62939aff6ea3a0ff837ba5ff7671aaff816d9dff6476afff61929cff",
        "4a889dff508da5ff5a8598ff736f95ff815a79ff876f6aff8e856dff7da66fff809791ff6fa09fffa47127ff806e41ff608558ff4c8671ff74908aff",
        "977a8dff84579cff776582ff56669aff529989ff337aa1ff4172a9ff4850aaff7446a4ff994884ff94775eff81a76dff63b85eff6aa577ff5ba05aff"
    ].joined()

    static let brighten = [
        "76507fff132925ff1ea7ddffdc09ffff6b66e6ffff1cf8ffa31daeff7c01b0ffd18ce6ff097123ff651f44ffff725eff479d01ff683e59ffdb52b5ff",
        "bb6dffffab0af4ffa3ad43ffdf338bffcffd79ff00ff15ff1ba451ff779ecbffe50d76ff009efbff65e121ffff963bfffff024fffdd587ffffc5c4ff",
        "00e4ffff9bf43dffd500f3ffff4c4dffffdaefff3ef04eff058e0cff2912fffff391e6ff425afbff86f543ff93a900ff00e616ffe9e3dfff9a70bdff",
        "e7aefbffdde581ffecf100ff3780ffffd55129ff80850cff30483cffcd28faff7e0a5bff6cbe00ff897356ffd75b00ffff289dffff2d40ff1d87ffff",
        "f27067ff617771ff9919ffff4f7800ffffa5feffffe0e3ffd4329afff6ea6affaaceffffb12620ff42a700ffff4e77ff279d86ffa97ae2ffcaf3beff",
        "00c9fdff8b871dff27cc38ff957dbefff100c2ffbc62b7ff85a107ffff4639ff5a7acbffff7d28ff07cf7affbed6c2ffff801fffff52a9ff6d96e3ff",
        "90dc89ff13914dff014affffffd0d6ff269006ffed4c47ff4478fffffaf8f9ffffe86fffac20ffff279bbaffff40e0ff369000ff00f840ffef2164ff",
        "f79344fff2566bff948d3bff61c1f6ff55ab8dff683828ffffb3cdff9f598bff00ff50ffa0ffd6ff7bb800ff68bb00ff36a663ff4b3cd1ffd0871cff",
        "9f53f7ff30ffbdffe420a1ffc56e2affb06001ff669a4bff737b00ff609affff2e1bf4ff04aa0bff00e0b0ffd53cddffff3d85ff1b201affb8d307ff",
        "f24d0cff171111ffffe800ffff7adbff8a56ffff33f5e1ff75e837ffdee2f4ffffee37ffffd827ff00fc9ffff94c00ffff7bf6ffef9b9cff8c8761ff",
        "083edaff2ffbd2ffc58758ffaf34b3ffa1e2e0ff36cc91ffff85baff008032ff46fbe7ffff386dfff91726ff006742ff266c7fff00ff9bff43aeb2ff",
        "00ffecffd9ff00ffb7c4f4ffffc132ff3193d8ff04ff32ffd82f82ff961a85ffc26d1eff652b3bff836ffdffa67295ff008affff55ff6cff1d679aff",
        "ffa478ff94bc90ff59ff45ff9883c5ffb11274ff5acdcbff002173ffff2559ff6f1029ff00cbceffff0f00ffe6b7d9ff540673ff9690ffff9d2041ff",
        "c7f2f2ff00359dffffdf4affe764f3ffff5915ffacc568ff9538baff9ed500ff82212affa0c333ff08ab7bff9855ffff0d368effffb752ff48545fff",
        "b07affff96f100fffbc189ff33d8c3ff622733ff9f889cff15bb51ff1462feffef05b5ff8447e4ffffabeeff6f10ffffc876cdff24b800ffb53072ff",
        "2fa04aff6bc216ff1ab64fff0ca655ffb12aaaff35c1edff945dddffbda7adfff4ff5bffff1d2eff00d952ff3fbdffff38ff17ff803816ff34bee2ff",
        "241684ff61b1afff1fc300ff91b7acffd3a1cdff76ff00ff0644ffff8e00f8ffff5f54ff438f04ff4943ffff8493e5fffcb621ff4c3a69ff83f88fff",
        "a302ebffd8ad17ffd39572ff4424ffff25dc87ffb3c904ffff05d4ff46ad3effff00bdffcc11a7ffddacacffea9dd4fffffa62ff0073e3ffd54480ff",
        "1d180cffff1286ff04c8ffff5549ffffe7f596ff00cef9ff29d100ff00f0e5ffc7b6d2ffff00ebff00cb9cff009bdefff56a0cffff24dffff829faff",
        "e90085ff9435d2ffa2edc6ffffe300ff0095ffff901470ff925100ffff45a6ffde4c4affb374cfffac41feff28ed5dff33ff19ffd0912efff88174ff",
        "274cffffff56a6ff6d99ffffb4fe51ff277affff00fff2fff12380ff5695f6ffcb82ddffb04cdeff16baffff6cce54ff77a0ffff40ff2bffbc5f3eff",
        "380364fff3cd7ffffb6a3aff00fbe5ff9da3ffffff091bff79a94cff25dc79ffb6dae4ffb600ffff3bd600ffe55effff0064ffff1cfd44ff42a1c6ff",
        "636209ff31dd6dff81a7b5ff9b6a87ff0075caffd438ffff02c543ffee3067ffff18abffa296f6ff81a104ffdf803eff332665ff00a40aff4ede58ff",
        "f753ffffa8720eff5800c9ffbd8b68ff4052b9ff00f8d4ff1800e6ff7226f2ff0f52adffff009cffff6e0fff29ff00ff28ffffff53d700ff08c321ff"
    ].joined()
}
