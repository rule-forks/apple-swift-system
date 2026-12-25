import Testing

@testable import SystemPackage

// The answers of the untouched apple/swift-system 1.9.1 for paths made from a
// stated seed. Each number is the digest of the answers of 500 cases, taken by
// running this file against 1.9.1.
@Suite
struct `FilePath Tests` {

    @Test
    func `answers as 1.9.1 does for random POSIX paths`() {
        check(
            windows: false,
            seed: 8361,
            expected: [
                0xa26e_1c94_1db3_174e, 0x49e3_dbcb_a5de_e29d, 0x1542_5755_c864_050f, 0xc067_5b41_fdac_6aaf, 0x9c15_6a43_d5da_bdcd,
                0xb78c_2aee_9fc5_94d9, 0xcae8_4677_87cc_b738, 0x46bf_2a5e_cb62_5e12, 0x28b2_8c3b_8c45_bb2b, 0xc81d_e802_82e8_eea0,
                0xe65e_3789_7a0c_57da, 0xad7d_8a0f_8ec2_a77c, 0x160c_33f8_c561_9925, 0x6651_3b80_fe7d_7e2f, 0x388a_dd4e_2cbc_ce78,
                0xaac4_48ee_0ac6_f5ca, 0x61dc_940d_83d0_1dac, 0x52aa_4805_0047_476b, 0x6edb_494a_1aa7_d358, 0x75fb_4e58_d1ef_7151,
            ]
        )
    }

    @Test
    func `answers as 1.9.1 does for random Windows paths`() {
        check(
            windows: true,
            seed: 1639,
            expected: [
                0x80de_9d42_edd1_3c5c, 0xf7bd_01cf_8160_e40c, 0xb48b_8585_5ad6_8211, 0x8778_45b3_b334_d69e, 0xd2f0_28f7_d608_fdc9,
                0x0a1a_34b3_a950_d990, 0xeec6_e863_a5c3_7efc, 0xe352_aecf_f7b5_9ded, 0xe0c9_c56a_d198_b779, 0x4f25_9444_88fe_a089,
                0x32a1_82ae_00fb_9b94, 0x3a00_f81b_0ed3_b4b0, 0xe17e_fd1b_ea4c_8178, 0x4f73_e4df_fd68_5377, 0xfd84_2413_11cf_ab49,
                0x2a0b_e8fa_042c_1f2e, 0x56ef_c602_1c80_18ea, 0x44c0_bd87_b268_74f5, 0xa4dc_b641_da58_2c86, 0xe2b1_0e90_6099_60ca,
            ]
        )
    }

    private func check(windows: Bool, seed: UInt64, expected: [UInt64]) {
        var answers: [String] = []
        _withWindowsPaths(enabled: windows) {
            var random = Random(state: seed)
            for _ in 0..<10_000 { answers.append(answer(&random, windows: windows)) }
        }
        let digests = stride(from: 0, to: answers.count, by: 500).map { start in
            digest(answers[start..<start + 500].joined(separator: "\n"))
        }
        #expect(digests == expected)
    }

    // FNV-1a, so that the numbers do not depend on the run.
    private func digest(_ text: String) -> UInt64 {
        text.utf8.reduce(0xcbf2_9ce4_8422_2325) { ($0 ^ UInt64($1)) &* 0x100_0000_01b3 }
    }

    private func text(_ random: inout Random, windows: Bool) -> String {
        let posix = ["/", "/", "/", "a", "b", "usr", ".", "..", "..", ".h", "x.y", "f.tar.gz", "é", "C:", "\\"]
        let drive = [
            "\\", "\\", "\\", "/", "C:", "c:", "UNC", "unc", "?", ".", "..", "server", "share",
            "Volume{1}", "a", "b", "x.y", ".h", "é",
        ]
        let heads = [
            "", "", "\\", "\\\\", "\\\\?\\", "\\\\.\\", "\\\\?\\UNC\\", "\\\\.\\UNC\\", "\\\\?\\unc\\", "C:",
            "C:\\", "//?/", "\\\\server\\share",
        ]
        var text = windows ? heads[random.below(heads.count)] : ""
        let pieces = windows ? drive : posix
        for _ in 0..<random.below(10) { text += pieces[random.below(pieces.count)] }
        return text
    }

    private func answer(_ random: inout Random, windows: Bool) -> String {
        let path = FilePath(text(&random, windows: windows))
        let components = Array(path.components)

        // Half of the second paths are a part of the first, so that prefixes and
        // suffixes are found as often as not.
        let other: FilePath
        switch random.below(4) {
        case 0:
            other = FilePath(root: path.root, path.components.prefix(random.below(components.count + 1)))

        case 1:
            other = FilePath(root: nil, path.components.suffix(random.below(components.count + 1)))

        default:
            other = FilePath(text(&random, windows: windows))
        }

        var removed = path
        let didRemove = removed.removePrefix(other)
        var shorter = path
        let didShorten = shorter.removeLastComponent()
        var normalized = path
        normalized.lexicallyNormalize()

        // 1.9.1 stops a debug build when it appends a component that reads as a
        // root by itself, such as `C:x`, so those are not appended.
        let appendable = !(components + Array(other.components)).contains { FilePath($0.string).root != nil }

        var edited = path
        if appendable, !components.isEmpty {
            let index = edited.components.index(edited.components.startIndex, offsetBy: random.below(components.count))
            if random.below(2) == 0 {
                edited.components.remove(at: index)
            } else {
                edited.components.insert(components[0], at: index)
            }
        }

        var renamed = path
        renamed.extension = random.below(2) == 0 ? "md" : nil

        let fields: [String] = [
            path.string,
            other.string,
            path.root?.string ?? "-",
            "\(path.isAbsolute)",
            components.map { "\($0.string):\($0.kind):\($0.stem):\($0.extension ?? "-")" }.joined(separator: ","),
            path.components.reversed().map(\.string).joined(separator: ","),
            "\(path.isLexicallyNormal)",
            normalized.string,
            appendable ? path.lexicallyResolving(other)?.string ?? "-" : "",
            "\(path.starts(with: other))",
            "\(path.ends(with: other))",
            "\(didRemove) \(removed.string)",
            "\(didShorten) \(shorter.string)",
            path.lastComponent?.string ?? "-",
            path.extension ?? "-",
            path.stem ?? "-",
            edited.string,
            renamed.string,
            appendable ? path.appending(other.components).string : "",
        ]
        return fields.joined(separator: "|")
    }
}

// SplitMix64.
private struct Random {
    var state: UInt64
}

extension Random {

    mutating func below(_ bound: Int) -> Int {
        state &+= 0x9E37_79B9_7F4A_7C15
        var value = state
        value = (value ^ (value >> 30)) &* 0xBF58_476D_1CE4_E5B9
        value = (value ^ (value >> 27)) &* 0x94D0_49BB_1331_11EB
        return Int((value ^ (value >> 31)) % UInt64(bound))
    }
}
