//
//  2352_Equal_Row_And_Column_Pairs.swift
//  
//
//  Created by Neildeep Mishra on 09/12/26.
//
//
// Link: https://leetcode.com/problems/equal-row-and-column-pairs/
// Category: Hash Map / Set
//
// Complexity:
// - Time: O(N^2) where N is the dimension of the N x N `grid`
// - Space: O(N^2) to store up to N rows of length N in the hash map
//

class Solution {
    func equalPairs(_ grid: [[Int]]) -> Int {
        let n = grid.count
        var rowCounts: [[Int]: Int] = [:]
        rowCounts.reserveCapacity(n)
        
        // Record the frequency of every row sequence
        for row in grid {
            rowCounts[row, default: 0] += 1
        }
        
        var equalPairCount = 0
        
        // Extract each column top-to-bottom and add the number of matching rows
        for c in 0..<n {
            var column: [Int] = []
            column.reserveCapacity(n)
            for r in 0..<n {
                column.append(grid[r][c])
            }
            equalPairCount += rowCounts[column, default: 0]
        }
        
        return equalPairCount
    }
}

/*
 // MARK: - Alternative Approach 1 (Declarative Functional Swift)
 // Level: Idiomatic / Concise
 //
 // Uses `reduce(into:)` to build the row frequency map and `map` to project each
 // column slice declaratively without explicit nested index loops.
 //
 // Real-World Trade-Offs:
 // - Compact and expressive for high-level application code.
 // - Allocates a new `[Int]` array per column via `map`, matching the primary solution's
 //   asymptotic complexity.
 // - Time: O(N^2), Space: O(N^2)
 
 class Solution {
     func equalPairs(_ grid: [[Int]]) -> Int {
         let rowCounts = grid.reduce(into: [[Int]: Int]()) { counts, row in
             counts[row, default: 0] += 1
         }
         
         return grid.indices.reduce(0) { total, colIndex in
             let column = grid.map { $0[colIndex] }
             return total + rowCounts[column, default: 0]
         }
     }
 }
 */

/*
 // MARK: - Alternative Approach 2 (Zero-Allocation Direct Comparison)
 // Level: Memory-Constrained / Hash-Free
 //
 // Compares every `(row, col)` pair directly in-place with an early `break` on the
 // first mismatched element, requiring zero auxiliary heap allocations.
 //
 // Real-World Trade-Offs:
 // - Strictly O(1) auxiliary space; ideal for embedded or tightly memory-budgeted environments
 //   with small matrix dimensions.
 // - Worst-case O(N^3) time when all elements are identical (e.g., an all-zeros matrix).
 // - Time: O(N^3), Space: O(1)
 
 class Solution {
     func equalPairs(_ grid: [[Int]]) -> Int {
         let n = grid.count
         var equalPairCount = 0
         
         for r in 0..<n {
             for c in 0..<n {
                 var isMatch = true
                 for k in 0..<n {
                     if grid[r][k] != grid[k][c] {
                         isMatch = false
                         break
                     }
                 }
                 if isMatch {
                     equalPairCount += 1
                 }
             }
         }
         
         return equalPairCount
     }
 }
 */

/*
 // MARK: - Alternative Approach 3 (Trie / Prefix Tree — Fail-Fast Column Traversal)
 // Level: Algorithmic / Prefix-Sharing Optimization
 //
 // Inserts every row into a Trie where terminal nodes store row frequencies. Each column
 // traverses the Trie element by element and aborts immediately on the first missing value.
 //
 // Real-World Trade-Offs:
 // - Avoids hashing full length-N arrays and fails fast on mismatched columns without
 //   materializing temporary column arrays.
 // - Compresses memory when many rows share common prefixes; however, pointer chasing across
 //   heap-allocated `TrieNode` objects has worse CPU cache locality than flat hash tables.
 // - Time: O(N^2), Space: O(N^2) worst case
 
 private final class TrieNode {
     var children: [Int: TrieNode] = [:]
     var count: Int = 0
 }
 
 class Solution {
     func equalPairs(_ grid: [[Int]]) -> Int {
         let root = TrieNode()
         let n = grid.count
         
         for row in grid {
             var current = root
             for value in row {
                 if let next = current.children[value] {
                     current = next
                 } else {
                     let newNode = TrieNode()
                     current.children[value] = newNode
                     current = newNode
                 }
             }
             current.count += 1
         }
         
         var equalPairCount = 0
         for c in 0..<n {
             var current: TrieNode? = root
             for r in 0..<n {
                 current = current?.children[grid[r][c]]
                 if current == nil { break }
             }
             equalPairCount += current?.count ?? 0
         }
         
         return equalPairCount
     }
 }
 */

/*
 // MARK: - Alternative Approach 4 (Senior Production Architecture: Generic Matrix Extension + Reusable Scratch Buffer)
 // Level: Scalable Library / Low-Allocation Design
 //
 // Generalizes row-column matching to any square 2D array of `Hashable` elements (strings,
 // enums, UUIDs, custom structs). Reuses a single pre-allocated `columnBuffer` via
 // `removeAll(keepingCapacity: true)` so column extraction performs zero per-column heap
 // allocations inside the main loop.
 //
 // Real-World Trade-Offs:
 // - Eliminates N temporary array allocations, reducing allocator pressure and ARC traffic
 //   under high-throughput workloads.
 // - Reusable across heterogeneous matrix types while preserving optimal O(N^2) performance.
 // - Time: O(N^2), Space: O(N^2)
 
 extension Array {
     /// Returns the number of `(row, column)` pairs whose element sequences are identical.
     func equalRowAndColumnPairCount<T: Hashable>() -> Int where Element == [T] {
         let n = count
         guard n > 0 else { return 0 }
         
         var rowFrequencies: [[T]: Int] = [:]
         rowFrequencies.reserveCapacity(n)
         
         for row in self {
             rowFrequencies[row, default: 0] += 1
         }
         
         // Single reusable buffer prevents N separate heap allocations across column scans
         var columnBuffer = [T]()
         columnBuffer.reserveCapacity(n)
         var equalPairCount = 0
         
         for col in 0..<n {
             columnBuffer.removeAll(keepingCapacity: true)
             for row in 0..<n {
                 columnBuffer.append(self[row][col])
             }
             equalPairCount += rowFrequencies[columnBuffer, default: 0]
         }
         
         return equalPairCount
     }
 }
 
 class Solution {
     func equalPairs(_ grid: [[Int]]) -> Int {
         grid.equalRowAndColumnPairCount()
     }
 }
 */
